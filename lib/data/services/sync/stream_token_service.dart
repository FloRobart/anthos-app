import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/services/api/sync/streams_api_client.dart';
import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [StreamTokenService].
final streamTokenServiceProvider = Provider<StreamTokenService>((ref) {
  final service = StreamTokenService(
    streamsApiClient: ref.read(streamsApiClientProvider),
  );

  /* A token belongs to the session that asked for it */
  ref.listen(authNotifierProvider, (_, _) => service.forget());

  return service;
});

/// Gives the access to the music files of the server, asked once and renewed before it expires.
class StreamTokenService {
  StreamTokenService({required this.streamsApiClient});

  final StreamsApiClient streamsApiClient;

  StreamToken? _token;
  Future<StreamToken>? _pendingRequest;

  /// A token valid long enough for a whole track.
  Future<String> readToken() async {
    final token = _token;
    if (token != null && _isValidLongEnough(token)) return token.token;

    final newToken = await (_pendingRequest ??= _requestToken());
    return newToken.token;
  }

  /// The address of the music file of a track on the server.
  Future<Uri> buildTrackFileUri(String fingerprint) async {
    return StreamsApiClient.buildTrackFileUri(fingerprint, await readToken());
  }

  /// The address of the cover of a track on the server.
  Future<Uri> buildCoverUri(String fingerprint) async {
    return StreamsApiClient.buildCoverUri(fingerprint, await readToken());
  }

  /// Forgets the token, after a logout.
  void forget() {
    _token = null;
    _pendingRequest = null;
  }

  bool _isValidLongEnough(StreamToken token) {
    final renewalTime = token.expiresAt.subtract(
      Constantes.streamTokenRenewalMargin,
    );
    return DateTime.now().isBefore(renewalTime);
  }

  Future<StreamToken> _requestToken() async {
    try {
      final token = await streamsApiClient.createStreamToken();
      _token = token;
      return token;
    } finally {
      _pendingRequest = null;
    }
  }
}
