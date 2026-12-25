import 'dart:convert';

import 'package:anthos_app/config/app_config.dart';
import 'package:anthos_app/data/models/sync/server_rows.dart';
import 'package:anthos_app/data/services/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [TracksApiClient].
final tracksApiClientProvider = Provider<TracksApiClient>((ref) {
  return TracksApiClient(apiClient: ref.read(apiClientProvider));
});

/// The music file to send to the server, read as a stream of bytes.
class TrackUpload {
  const TrackUpload({
    required this.fingerprint,
    required this.fileName,
    required this.fileSize,
    required this.mimeType,
    required this.bytes,
  });

  final String fingerprint;
  final String fileName;
  final int fileSize;
  final String mimeType;
  final Stream<List<int>> bytes;
}

/// Client of the music files of anthos-api.
class TracksApiClient {
  const TracksApiClient({required this.apiClient});

  final ApiClient apiClient;

  /// Sends the music file of a track. Returns the track as the server knows it now, with the tags
  /// it read in the file.
  Future<ServerTrack> uploadTrackFile(
    TrackUpload upload, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.dio.put<dynamic>(
      '${AppConfig.dataUrl}/tracks/${upload.fingerprint}/file',
      data: upload.bytes,
      cancelToken: cancelToken,
      options: Options(
        extra: {'authenticated': true},
        contentType: upload.mimeType,
        /* A large file takes minutes on a slow connection */
        sendTimeout: const Duration(minutes: 30),
        receiveTimeout: const Duration(minutes: 5),
        headers: {
          Headers.contentLengthHeader: upload.fileSize,
          'X-File-Name': encodeHeaderText(upload.fileName),
        },
      ),
    );

    return ServerTrack.fromJson(readJsonObject(response.data));
  }
}

/// Writes a text in a header: the server reads its bytes as UTF-8, while a header carries one byte
/// per character. Each byte of the UTF-8 text becomes one character.
String encodeHeaderText(String text) => latin1.decode(utf8.encode(text));
