import 'dart:convert';
import 'dart:io';

import 'package:anthos_app/config/app_config.dart';
import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/services/api/api_client.dart';
import 'package:anthos_app/data/services/api/sync/tracks_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_transfers.dart';
import '../../helpers/test_library.dart';

const String _fingerprint = 'a';

/// The real client, over a real HTTP connection: only this one refuses an invalid header.
void main() {
  test('sends a music file whose name holds accents', () async {
    final receivedFileNames = <String?>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) => _answerUpload(request, receivedFileNames));

    AppConfig.dataUrl = 'http://127.0.0.1:${server.port}';
    final dio = Dio();
    addTearDown(() => dio.close(force: true));

    final transferService = await buildTestTransferService(
      library: _buildLibraryWithFile('/music/Été – Don’t stop.mp3'),
      tracksApiClient: TracksApiClient(apiClient: ApiClient(dio: dio)),
    );

    await transferService.wakeUp();

    expect(receivedFileNames, ['$_fingerprint.mp3']);
    expect(transferService.status.uploads.doneCount, 1);
  });
}

StoredLibrary _buildLibraryWithFile(String path) {
  return StoredLibrary(
    tracks: [
      buildTestTrack(_fingerprint)
          .copyWith(isKnownByServer: true, localPath: path),
    ],
    localFiles: [
      LocalFileRecord(
        path: path,
        fingerprint: _fingerprint,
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

Future<void> _answerUpload(
  HttpRequest request,
  List<String?> receivedFileNames,
) async {
  receivedFileNames.add(request.headers.value('X-File-Name'));
  await request.drain<void>();

  request.response.headers.contentType = ContentType.json;
  request.response.write(
    jsonEncode({
      'fingerprint': _fingerprint,
      'title': 'Été',
      'duration_ms': 180000,
      'file_size': 1000,
      'file_extension': 'mp3',
      'is_uploaded': true,
      'has_cover': false,
      'weight_level': 0,
      'play_count': 0,
      'is_deleted': false,
    }),
  );
  await request.response.close();
}
