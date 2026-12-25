import 'package:anthos_app/config/shared_preferences_keys.dart';
import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/models/sync/server_rows.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/services/api/sync/tracks_api_client.dart';
import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/network/network_metering.dart';
import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:anthos_app/data/services/sync/transfer_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_library_storage.dart';
import '../../helpers/test_jwt.dart';
import '../../helpers/test_library.dart';

void main() {
  test('tries the files again after a server out of reach', () async {
    final tracksApiClient = _FailingTracksApiClient(statusCode: 502);
    final transferService = await _buildTransferService(tracksApiClient);

    await transferService.wakeUp();
    expect(tracksApiClient.sentFingerprints, ['a']);

    await transferService.wakeUp();
    expect(tracksApiClient.sentFingerprints, ['a', 'a']);
  });

  test(
    'sets aside a file the server refuses, and sends the next one',
    () async {
      final tracksApiClient = _FailingTracksApiClient(statusCode: 415);
      final transferService = await _buildTransferService(tracksApiClient);

      await transferService.wakeUp();
      await transferService.wakeUp();

      expect(tracksApiClient.sentFingerprints, ['a', 'b']);
    },
  );
}

/// The transfers of a logged in user, whose device holds two files the server does not have.
Future<TransferService> _buildTransferService(
  TracksApiClient tracksApiClient,
) async {
  SharedPreferences.setMockInitialValues({
    SharedPreferencesKeys.jwtToken: buildTestJwt('user@example.com'),
  });
  final preferences = await SharedPreferences.getInstance();
  final store = LibraryStore(
    storage: FakeLibraryStorage(Future.value(_buildStoredLibrary(['a', 'b']))),
  );
  await store.load();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      libraryStoreProvider.overrideWithValue(store),
      tracksApiClientProvider.overrideWithValue(tracksApiClient),
      deviceFilesProvider.overrideWithValue(_FakeDeviceFiles()),
      networkMeteringProvider.overrideWithValue(_FreeNetwork()),
    ],
  );
  addTearDown(container.dispose);

  return container.read(transferServiceProvider);
}

StoredLibrary _buildStoredLibrary(List<String> fingerprints) {
  return StoredLibrary(
    tracks: [
      for (final fingerprint in fingerprints)
        buildTestTrack(fingerprint).copyWith(isKnownByServer: true),
    ],
    localFiles: [
      for (final fingerprint in fingerprints)
        LocalFileRecord(
          path: '/music/$fingerprint.mp3',
          fingerprint: fingerprint,
          size: 1000,
          modifiedAtMilliseconds: 0,
          isDownloaded: false,
        ),
    ],
    playlists: const [],
    playlistEntries: const [],
    syncCursor: 0,
  );
}

/// A server that answers to every file with the same error.
class _FailingTracksApiClient implements TracksApiClient {
  _FailingTracksApiClient({required this.statusCode});

  final int statusCode;
  final List<String> sentFingerprints = [];

  @override
  Future<ServerTrack> uploadTrackFile(
    TrackUpload upload, {
    CancelToken? cancelToken,
  }) async {
    sentFingerprints.add(upload.fingerprint);

    final requestOptions = RequestOptions();
    throw DioException(
      requestOptions: requestOptions,
      response: Response<dynamic>(
        requestOptions: requestOptions,
        statusCode: statusCode,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

class _FakeDeviceFiles implements DeviceFiles {
  @override
  bool get isAvailable => true;

  @override
  Future<int?> readFileSize(String path) async => 1000;

  @override
  Stream<List<int>> openRead(String path) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

class _FreeNetwork implements NetworkMetering {
  @override
  Future<bool> isActiveNetworkMetered() async => false;
}
