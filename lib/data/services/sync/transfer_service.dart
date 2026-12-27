import 'dart:async';

import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/library/local_files_repository.dart';
import 'package:anthos_app/data/repositories/library/sync_changes_repository.dart';
import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/data/services/api/api_client.dart';
import 'package:anthos_app/data/services/api/sync/tracks_api_client.dart';
import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/network/network_metering.dart';
import 'package:anthos_app/data/services/scan/audio_formats.dart';
import 'package:anthos_app/data/services/sync/stream_token_service.dart';
import 'package:anthos_app/data/services/sync/transfer_inventory.dart';
import 'package:anthos_app/domain/models/sync/failed_transfer.dart';
import 'package:anthos_app/domain/models/sync/transfer_status.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

/* Longest wait asked by a busy server before the next transfer */
const Duration _maximumRetryDelay = Duration(minutes: 1);

/* Time between two looks at the network while the files wait for the Wi-Fi: they leave soon after
   it comes back, instead of at the next synchronisation */
const Duration _networkCheckInterval = Duration(seconds: 30);

/// Provides the [TransferService].
final transferServiceProvider = Provider<TransferService>((ref) {
  final service = TransferService(
    store: ref.read(libraryStoreProvider),
    syncChangesRepository: ref.read(syncChangesRepositoryProvider),
    localFilesRepository: ref.read(localFilesRepositoryProvider),
    settingsRepository: ref.read(settingsRepositoryProvider),
    tracksApiClient: ref.read(tracksApiClientProvider),
    streamTokenService: ref.read(streamTokenServiceProvider),
    dio: ref.read(dioProvider),
    deviceFiles: ref.read(deviceFilesProvider),
    networkMetering: ref.read(networkMeteringProvider),
    authManager: ref.read(authNotifierProvider.notifier),
  );
  ref.onDispose(service.dispose);

  return service;
});

/// Transfers the music files between this device and the server, one at a time: sends the
/// files of this device, then downloads the ones of the other devices.
class TransferService {
  TransferService({
    required this.store,
    required this.syncChangesRepository,
    required this.localFilesRepository,
    required this.settingsRepository,
    required this.tracksApiClient,
    required this.streamTokenService,
    required this.dio,
    required this.deviceFiles,
    required this.networkMetering,
    required this.authManager,
  });

  final LibraryStore store;
  final SyncChangesRepository syncChangesRepository;
  final LocalFilesRepository localFilesRepository;
  final SettingsRepository settingsRepository;
  final TracksApiClient tracksApiClient;
  final StreamTokenService streamTokenService;
  final Dio dio;
  final DeviceFiles deviceFiles;
  final NetworkMetering networkMetering;
  final AuthManager authManager;

  /* What the transfers are doing. The numbers of files are not in it: see [status] */
  final BehaviorSubject<TransferStatus> _activity = BehaviorSubject.seeded(
    const TransferStatus(),
  );

  /* Tracks whose transfer failed for a reason of their own: not tried again before the next launch */
  final Map<String, TransferFailure> _failuresByFingerprint = {};
  bool _isServerFull = false;
  bool _isRunning = false;
  bool _isRequestedAgain = false;
  CancelToken? _currentTransfer;
  Timer? _nextNetworkCheck;

  /// Where the transfers stand now. The files are counted in the library each time: the numbers
  /// are right from the launch, without network, and after a scan or a synchronisation.
  TransferStatus get status {
    final settings = settingsRepository.settings;
    final inventory = _takeInventory();

    return _activity.value.copyWith(
      uploads: inventory.countUploads(isEnabled: settings.isUploadEnabled),
      downloads: inventory.countDownloads(
        isEnabled: settings.isDownloadEnabled,
      ),
    );
  }

  /// Where the transfers stand, at each change of the transfers, of the library or of the settings.
  Stream<TransferStatus> get statusChanges {
    return Rx.merge<void>([
      _activity,
      store.snapshots,
      settingsRepository.changes,
    ]).map((_) => status);
  }

  /// Starts the transfers that wait. Asked while they run, they look again for files once done.
  Future<void> wakeUp() async {
    if (_isRunning) {
      _isRequestedAgain = true;
      return;
    }

    _nextNetworkCheck?.cancel();
    String? pauseReason;
    _isRunning = true;
    try {
      do {
        _isRequestedAgain = false;
        pauseReason = await _transferWaitingFiles();
      } while (_isRequestedAgain);
    } catch (error) {
      debugPrint('Transfers stopped: $error');
    } finally {
      _isRunning = false;
      _activity.add(TransferStatus(pauseReason: pauseReason));
    }
  }

  /// Stops the current transfer, after a logout.
  void stop() {
    _nextNetworkCheck?.cancel();
    _currentTransfer?.cancel();
    _failuresByFingerprint.clear();
    _isServerFull = false;
    _activity.add(const TransferStatus());
  }

  void dispose() {
    _nextNetworkCheck?.cancel();
    _currentTransfer?.cancel();
    _activity.close();
  }

  TransferInventory _takeInventory() {
    return TransferInventory(
      library: store.state,
      failuresByFingerprint: _failuresByFingerprint,
    );
  }

  /// Transfers the files that wait, one after the other. Returns why the last ones must still
  /// wait, written for the user, or null when nothing holds them back.
  Future<String?> _transferWaitingFiles() async {
    if (!deviceFiles.isAvailable) return null;
    await store.ready;

    while (authManager.isAuthenticated) {
      final track = _findNextTrack();
      if (track == null) {
        return _isServerFull ? 'Espace du serveur plein' : null;
      }
      if (await _mustWaitForWifi()) {
        _nextNetworkCheck = Timer(_networkCheckInterval, wakeUp);
        return 'En attente d\'un réseau Wi-Fi';
      }

      /* A file to send is on the device, a file to download is not there yet */
      await (track.isStoredOnDevice ? _upload(track) : _download(track));
    }

    return null;
  }

  /// The track of the next file to transfer: the files to send go first, then the ones to download.
  Track? _findNextTrack() {
    final settings = settingsRepository.settings;
    final inventory = _takeInventory();

    final canUpload = settings.isUploadEnabled && !_isServerFull;
    final trackToUpload = canUpload ? inventory.findNextUpload() : null;
    if (trackToUpload != null) return trackToUpload;

    return settings.isDownloadEnabled ? inventory.findNextDownload() : null;
  }

  Future<bool> _mustWaitForWifi() async {
    if (settingsRepository.settings.areMeteredTransfersAllowed) return false;

    return networkMetering.isActiveNetworkMetered();
  }

  Future<void> _upload(Track track) async {
    final localPath = track.localPath!;
    final fileSize = await deviceFiles.readFileSize(localPath);
    if (fileSize == null) {
      _setAside(track, TransferFailure.missingOnDevice);
      return;
    }

    _activity.add(
      TransferStatus(currentTitle: track.title, isCurrentUpload: true),
    );
    await _runTransfer(track, (cancelToken) async {
      final serverTrack = await tracksApiClient.uploadTrackFile(
        TrackUpload(
          fingerprint: track.fingerprint,
          fileExtension: track.fileExtension,
          fileSize: fileSize,
          mimeType: audioMimeTypeOf(track.fileExtension),
          bytes: deviceFiles.openRead(localPath),
        ),
        cancelToken: cancelToken,
      );
      syncChangesRepository.applyUploadedTrack(serverTrack);
    });
  }

  Future<void> _download(Track track) async {
    _activity.add(TransferStatus(currentTitle: track.title));

    await _runTransfer(track, (cancelToken) async {
      final finalPath = await deviceFiles.downloadPathOf(
        track.fingerprint,
        track.fileExtension,
      );
      final partialPath = '$finalPath.part';

      await dio.downloadUri(
        await streamTokenService.buildTrackFileUri(track.fingerprint),
        partialPath,
        cancelToken: cancelToken,
        options: Options(
          extra: {'authenticated': false},
          receiveTimeout: const Duration(minutes: 5),
        ),
      );

      final downloadedFile = await deviceFiles.finishDownload(
        partialPath: partialPath,
        finalPath: finalPath,
        expectedFingerprint: track.fingerprint,
      );
      if (downloadedFile == null) {
        _setAside(track, TransferFailure.damaged);
        return;
      }

      localFilesRepository.addDownloadedFile(downloadedFile);
    });
  }

  /// Runs a transfer, and decides what its failure means: a full server stops the uploads, a
  /// busy server is waited for, a file refused or impossible to request is set aside, a lost
  /// network or a server out of reach stops everything.
  Future<void> _runTransfer(
    Track track,
    Future<void> Function(CancelToken cancelToken) transfer,
  ) async {
    final cancelToken = CancelToken();
    _currentTransfer = cancelToken;

    try {
      await transfer(cancelToken);
    } on DioException catch (error) {
      await _handleTransferError(track, error);
    } finally {
      _currentTransfer = null;
    }
  }

  Future<void> _handleTransferError(Track track, DioException error) async {
    final statusCode = error.response?.statusCode;

    if (statusCode == 507) {
      _isServerFull = true;
      return;
    }
    if (statusCode == 429 || statusCode == 503) {
      await Future<void>.delayed(_readRetryDelay(error.response!));
      return;
    }
    final isServerUnreachable = statusCode == 502 || statusCode == 504;
    if (statusCode != null && !isServerUnreachable) {
      _setAside(track, _describeRefusal(track, statusCode));
      return;
    }

    /* The request could not even be written: trying it again would block the next files forever */
    final isRequestInvalid = error.error is FormatException;
    if (isRequestInvalid) {
      debugPrint('Transfer of ${track.fingerprint} set aside: $error');
      _setAside(track, TransferFailure.invalidRequest);
      return;
    }

    /* No answer, or the proxy could not reach the API while it restarts: the file is not at
       fault, the next wake up tries again */
    throw error;
  }

  /// Leaves a file out of the next transfers, and keeps the reason to show it to the user.
  void _setAside(Track track, TransferFailure failure) {
    _failuresByFingerprint[track.fingerprint] = failure;
  }

  TransferFailure _describeRefusal(Track track, int statusCode) {
    /* A file to send is on the device: only the one of a download can be missing on the server */
    final isDownload = !track.isStoredOnDevice;
    if (isDownload && statusCode == 404) return TransferFailure.missingOnServer;
    if (statusCode == 413) return TransferFailure.tooLarge;

    return statusCode >= 500
        ? TransferFailure.serverError
        : TransferFailure.refused;
  }

  Duration _readRetryDelay(Response<dynamic> response) {
    final seconds = int.tryParse(response.headers.value('retry-after') ?? '');
    final delay = Duration(seconds: seconds ?? 10);

    return delay > _maximumRetryDelay ? _maximumRetryDelay : delay;
  }
}
