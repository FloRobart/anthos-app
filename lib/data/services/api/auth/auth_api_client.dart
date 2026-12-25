import 'package:anthos_app/config/app_config.dart';
import 'package:anthos_app/data/services/api/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [AuthApiClient].
final authApiClientProvider = Provider<AuthApiClient>((ref) {
  return AuthApiClient(apiClient: ref.read(apiClientProvider));
});

/// Client of the authentication API (FlorAccess): login with a code sent by email, and deletion
/// of the account.
class AuthApiClient {
  const AuthApiClient({required this.apiClient});

  final ApiClient apiClient;

  static String get _baseUrl => '${AppConfig.authUrl}/users';

  /// Asks for a login code sent to the email address. FlorAccess creates the account if it does
  /// not exist yet: there is no difference between login and sign up.
  /// Returns the token that goes with this code, needed to confirm it.
  Future<String> requestLoginCode(String email) async {
    final response = await apiClient.request(
      HttpMethod.post,
      '$_baseUrl/login/request',
      authenticated: false,
      body: {'email': email},
    );

    return readJsonObject(response.data)['token'] as String;
  }

  /// Confirms the code received by email. Returns the JWT of the user.
  Future<String> confirmLoginCode(
    String email,
    String token,
    String secret,
  ) async {
    final response = await apiClient.request(
      HttpMethod.post,
      '$_baseUrl/login/confirm',
      authenticated: false,
      body: {'email': email, 'token': token, 'secret': secret},
    );

    return readJsonObject(response.data)['jwt'] as String;
  }
}
