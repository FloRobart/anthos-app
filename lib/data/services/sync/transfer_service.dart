import 'dart:async';

import 'package:anthos_app/config/constantes.dart';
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
import 'package:anthos_app/domain/models/sync/transfer_status.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

/* Longest wait asked by a busy server before the next transfer */
const Duration _maximumRetryDelay = Duration(minutes: 1);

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

  final BehaviorSubject<TransferStatus> _status = BehaviorSubject.seeded(
    const TransferStatus(),
  );

  /* Tracks whose transfer failed for a reason of their own: not tried again before the next launch */
  final Set<String> _failedFingerprints = {};
  bool _isServerFull = false;
  bool _isRunning = false;
  bool _isRequestedAgain = false;
  CancelToken? _currentTransfer;

  Stream<TransferStatus> get statusChanges => _status.stream;

  /// Starts the transfers that wait. Asked while they run, they look again for files once done.
  Future<void> wakeUp() async {
    if (_isRunning) {
      _isRequestedAgain = true;
      return;
    }

    _isRunning = true;
    try {
      do {
        _isRequestedAgain = false;
        await _transferWaitingFiles();
      } while (_isRequestedAgain);
    } catch (error) {
      debugPrint('Transfers stopped: $error');
    } finally {
      _isRunning = false;
      _publishStatus();
    }
  }

  /// Stops the current transfer, after a logout.
  void stop() {
    _currentTransfer?.cancel();
    _failedFingerprints.clear();
    _isServerFull = false;
    _status.add(const TransferStatus());
  }

  void dispose() {
    _currentTransfer?.cancel();
    _status.close();
  }

  Future<void> _transferWaitingFiles() async {
    if (!deviceFiles.isAvailable) return;
    await store.ready;

    while (authManager.isAuthenticated) {
      final pauseReason = await _findPauseReason();
      if (pauseReason != null) {
        _publishStatus(pauseReason: pauseReason);
        return;
      }

      final hasTransferred = await _transferNextFile();
      if (!hasTransferred) return;
    }
  }

  /// Transfers the next file: a file to send first, then a file to download. Returns false when
  /// none waits.
  Future<bool> _transferNextFile() async {
    final settings = settingsRepository.settings;

    final trackToUpload = settings.isUploadEnabled && !_isServerFull
        ? _findTracksToUpload().firstOrNull
        : null;
    if (trackToUpload != null) {
      await _upload(trackToUpload);
      return true;
    }

    final trackToDownload = settings.isDownloadEnabled
        ? _findTracksToDownload().firstOrNull
        : null;
    if (trackToDownload != null) {
      await _download(trackToDownload);
      return true;
    }

    return false;
  }

  /// Why the transfers must wait, written for the user. Null when they can go on.
  Future<String?> _findPauseReason() async {
    if (settingsRepository.settings.areMeteredTransfersAllowed) return null;

    final isMetered = await networkMetering.isActiveNetworkMetered();
    return isMetered ? 'En attente d\'un réseau Wi-Fi' : null;
  }

  Iterable<Track> _findTracksToUpload() {
    return store.state.tracks.values.where((track) {
      return track.localPath != null &&
          !track.isUploaded &&
          !track.isDeleted &&
          track.isKnownByServer &&
          track.fileSize <= Constantes.maximumUploadedFileSize &&
          !_failedFingerprints.contains(track.fingerprint);
    });
  }

  Iterable<Track> _findTracksToDownload() {
    return store.state.tracks.values.where((track) {
      return track.localPath == null &&
          track.isUploaded &&
          !track.isDeleted &&
          !_failedFingerprints.contains(track.fingerprint);
    });
  }

  Future<void> _upload(Track track) async {
    final localPath = track.localPath!;
    final fileSize = await deviceFiles.readFileSize(localPath);
    if (fileSize == null) {
      _failedFingerprints.add(track.fingerprint);
      return;
    }

    _publishStatus(currentTrack: track, isCurrentUpload: true);
    await _runTransfer(track, (cancelToken) async {
      final serverTrack = await tracksApiClient.uploadTrackFile(
        TrackUpload(
          fingerprint: track.fingerprint,
          fileName: localPath.split(RegExp(r'[/\\]')).last,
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
    _publishStatus(currentTrack: track, isCurrentUpload: false);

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
        _failedFingerprints.add(track.fingerprint);
        return;
      }

      localFilesRepository.addDownloadedFile(downloadedFile);
    });
  }

  /// Runs a transfer, and decides what its failure means: a full server stops the uploads, a
  /// busy server is waited for, a file refused is set aside, a lost network or a server out of
  /// reach stops everything.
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
      _failedFingerprints.add(track.fingerprint);
      return;
    }

    /* No answer, or the proxy could not reach the API while it restarts: the file is not at
       fault, the next wake up tries again */
    throw error;
  }

  Duration _readRetryDelay(Response<dynamic> response) {
    final seconds = int.tryParse(response.headers.value('retry-after') ?? '');
    final delay = Duration(seconds: seconds ?? 10);

    return delay > _maximumRetryDelay ? _maximumRetryDelay : delay;
  }

  void _publishStatus({
    Track? currentTrack,
    bool isCurrentUpload = false,
    String? pauseReason,
  }) {
    final settings = settingsRepository.settings;

    _status.add(
      TransferStatus(
        pendingUploadCount: settings.isUploadEnabled
            ? _findTracksToUpload().length
            : 0,
        pendingDownloadCount: settings.isDownloadEnabled
            ? _findTracksToDownload().length
            : 0,
        currentTitle: currentTrack?.title,
        isCurrentUpload: isCurrentUpload,
        pauseReason:
            pauseReason ?? (_isServerFull ? 'Espace du serveur plein' : null),
      ),
    );
  }
}
