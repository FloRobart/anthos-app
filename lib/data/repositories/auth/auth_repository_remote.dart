import 'package:anthos_app/data/services/api/auth/auth_api_client.dart';

class AuthRepositoryRemote {
  const AuthRepositoryRemote({required this.authApiClient});

  final AuthApiClient authApiClient;

  /// Asks for a login code sent by email. Returns the token that goes with the code.
  Future<String> requestLoginCode(String email) {
    return authApiClient.requestLoginCode(email);
  }

  /// Confirms the login code. Returns the JWT of the user.
  Future<String> confirmLoginCode(String email, String token, String secret) {
    return authApiClient.confirmLoginCode(email, token, secret);
  }
}
