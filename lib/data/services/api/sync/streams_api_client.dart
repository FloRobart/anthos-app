import 'package:anthos_app/config/app_config.dart';
import 'package:anthos_app/data/models/sync/json_fields.dart';
import 'package:anthos_app/data/services/api/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [StreamsApiClient].
final streamsApiClientProvider = Provider<StreamsApiClient>((ref) {
  return StreamsApiClient(apiClient: ref.read(apiClientProvider));
});

/// An access to the music files of the user, written in their addresses: the players of the
/// browsers and of Android cannot add the JWT to their requests.
class StreamToken {
  const StreamToken({required this.token, required this.expiresAt});

  final String token;
  final DateTime expiresAt;
}

/// Client of the streams of anthos-api: the music files and the covers of the server.
class StreamsApiClient {
  const StreamsApiClient({required this.apiClient});

  final ApiClient apiClient;

  static String get _baseUrl => '${AppConfig.dataUrl}/streams';

  /// Gets a new access to the music files of the user, valid for a few hours.
  Future<StreamToken> createStreamToken() async {
    final response = await apiClient.request(
      HttpMethod.post,
      '$_baseUrl/tokens',
    );
    final json = readJsonObject(response.data);

    return StreamToken(
      token: readRequiredString(json, 'token'),
      expiresAt: readRequiredDate(json, 'expires_at'),
    );
  }

  /// Address of the music file of a track.
  static Uri buildTrackFileUri(String fingerprint, String token) {
    return Uri.parse('$_baseUrl/$fingerprint')
        .replace(queryParameters: {'token': token});
  }

  /// Address of the cover of a track.
  static Uri buildCoverUri(String fingerprint, String token) {
    return Uri.parse('$_baseUrl/$fingerprint/cover')
        .replace(queryParameters: {'token': token});
  }
}
