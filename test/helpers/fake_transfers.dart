import 'package:anthos_app/config/shared_preferences_keys.dart';
import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/models/sync/server_rows.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/services/api/api_client.dart';
import 'package:anthos_app/data/services/api/sync/tracks_api_client.dart';
import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/network/network_metering.dart';
import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:anthos_app/data/services/sync/stream_token_service.dart';
import 'package:anthos_app/data/services/sync/transfer_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_library_storage.dart';
import 'test_jwt.dart';
import 'test_library.dart';

/// The transfers of a logged in user whose device holds [library]. The server answers to each
/// download with [downloadErrorStatusCode] when it is given, the files of [damagedFingerprints]
/// arrive damaged, and the ones of [missingFingerprints] are not on the device anymore.
Future<TransferService> buildTestTransferService({
  required StoredLibrary library,
  TracksApiClient? tracksApiClient,
  FakeNetworkMetering? networkMetering,
  int? downloadErrorStatusCode,
  Set<String> damagedFingerprints = const {},
  Set<String> missingFingerprints = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    SharedPreferencesKeys.jwtToken: buildTestJwt('user@example.com'),
  });
  final preferences = await SharedPreferences.getInstance();
  final store = LibraryStore(
    storage: FakeLibraryStorage(Future.value(library)),
  );
  await store.load();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      libraryStoreProvider.overrideWithValue(store),
      tracksApiClientProvider.overrideWithValue(
        tracksApiClient ?? FakeTracksApiClient(),
      ),
      streamTokenServiceProvider.overrideWithValue(_FakeStreamTokenService()),
      dioProvider.overrideWithValue(
        _FakeDio(errorStatusCode: downloadErrorStatusCode),
      ),
      deviceFilesProvider.overrideWithValue(
        _FakeDeviceFiles(
          damagedFingerprints: damagedFingerprints,
          missingFingerprints: missingFingerprints,
        ),
      ),
      networkMeteringProvider.overrideWithValue(
        networkMetering ?? FakeNetworkMetering(isMetered: false),
      ),
    ],
  );
  addTearDown(container.dispose);

  return container.read(transferServiceProvider);
}

/// A library already synchronised with the server: only its files may still have to be transferred.
StoredLibrary buildSyncedLibrary({
  List<String> sent = const [],
  List<String> toSend = const [],
  List<String> downloaded = const [],
  List<String> toDownload = const [],
}) {
  return StoredLibrary(
    tracks: [
      for (final fingerprint in toSend)
        buildTestTrack(fingerprint).copyWith(isKnownByServer: true),
      for (final fingerprint in [...sent, ...downloaded, ...toDownload])
        buildTestTrack(
          fingerprint,
          isUploaded: true,
        ).copyWith(isKnownByServer: true),
    ],
    localFiles: [
      for (final fingerprint in [...sent, ...toSend])
        buildTestLocalFile(fingerprint),
      for (final fingerprint in downloaded)
        buildTestLocalFile(fingerprint, isDownloaded: true),
    ],
    playlists: const [],
    playlistEntries: const [],
    syncCursor: 0,
  );
}

LocalFileRecord buildTestLocalFile(
  String fingerprint, {
  bool isDownloaded = false,
}) {
  return LocalFileRecord(
    path: _localPathOf(fingerprint),
    fingerprint: fingerprint,
    size: 1000,
    modifiedAtMilliseconds: 0,
    isDownloaded: isDownloaded,
  );
}

String _localPathOf(String fingerprint) => '/music/$fingerprint.mp3';

DioException _buildServerError(int statusCode) {
  final requestOptions = RequestOptions();

  return DioException(
    requestOptions: requestOptions,
    response: Response<dynamic>(
      requestOptions: requestOptions,
      statusCode: statusCode,
    ),
  );
}

/// A server that keeps every file it receives, or answers to each of them with [errorStatusCode].
/// The requests of [invalidFingerprints] fail before they leave the device.
class FakeTracksApiClient implements TracksApiClient {
  FakeTracksApiClient({
    this.errorStatusCode,
    this.invalidFingerprints = const {},
  });

  final int? errorStatusCode;
  final Set<String> invalidFingerprints;
  final List<String> receivedFingerprints = [];

  @override
  Future<ServerTrack> uploadTrackFile(
    TrackUpload upload, {
    CancelToken? cancelToken,
  }) async {
    receivedFingerprints.add(upload.fingerprint);

    if (invalidFingerprints.contains(upload.fingerprint)) {
      throw DioException(
        requestOptions: RequestOptions(),
        error: const FormatException('Invalid HTTP header field value'),
      );
    }

    final statusCode = errorStatusCode;
    if (statusCode != null) throw _buildServerError(statusCode);

    return ServerTrack.fromJson({
      'fingerprint': upload.fingerprint,
      'title': 'Titre ${upload.fingerprint}',
      'duration_ms': 180000,
      'file_size': upload.fileSize,
      'file_extension': 'mp3',
      'is_uploaded': true,
      'has_cover': false,
      'weight_level': 0,
      'play_count': 0,
      'is_deleted': false,
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

class _FakeStreamTokenService implements StreamTokenService {
  @override
  Future<Uri> buildTrackFileUri(String fingerprint) async {
    return Uri.parse('https://example.com/streams/$fingerprint');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

/// Downloads every file at once, without writing it, or answers to each of them with
/// [errorStatusCode].
class _FakeDio implements Dio {
  _FakeDio({this.errorStatusCode});

  final int? errorStatusCode;

  @override
  Future<Response<dynamic>> downloadUri(
    Uri uri,
    dynamic savePath, {
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
    bool deleteOnError = true,
    FileAccessMode fileAccessMode = FileAccessMode.write,
    String lengthHeader = Headers.contentLengthHeader,
    Object? data,
    Options? options,
  }) async {
    final statusCode = errorStatusCode;
    if (statusCode != null) throw _buildServerError(statusCode);

    return Response<dynamic>(requestOptions: RequestOptions());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

/// The files of a device: every one can be read but the ones of [missingFingerprints], and every
/// download holds the right music but the ones of [damagedFingerprints].
class _FakeDeviceFiles implements DeviceFiles {
  _FakeDeviceFiles({
    required this.damagedFingerprints,
    required this.missingFingerprints,
  });

  final Set<String> damagedFingerprints;
  final Set<String> missingFingerprints;

  @override
  bool get isAvailable => true;

  @override
  Future<int?> readFileSize(String path) async {
    return missingFingerprints.map(_localPathOf).contains(path) ? null : 1000;
  }

  @override
  Stream<List<int>> openRead(String path) {
    return Stream.value(List.filled(1000, 0));
  }

  @override
  Future<String> downloadPathOf(
    String fingerprint,
    String fileExtension,
  ) async {
    return '/downloads/$fingerprint.$fileExtension';
  }

  @override
  Future<LocalFileRecord?> finishDownload({
    required String partialPath,
    required String finalPath,
    required String expectedFingerprint,
  }) async {
    if (damagedFingerprints.contains(expectedFingerprint)) return null;

    return buildTestLocalFile(expectedFingerprint, isDownloaded: true);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

/// A network whose kind changes when the test says so.
class FakeNetworkMetering implements NetworkMetering {
  FakeNetworkMetering({required this.isMetered});

  bool isMetered;

  @override
  Future<bool> isActiveNetworkMetered() async => isMetered;
}
