import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:dio/dio.dart';

/// Dio interceptor that adds the JWT to the authenticated requests, and ends the session when the
/// server refuses this JWT.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.authManager});

  final AuthManager authManager;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    /* A request that does not require authentication goes without the Authorization header */
    if (!_requiresAuthentication(options)) {
      handler.next(options);
      return;
    }

    final token = authManager.getJwt;
    if (!authManager.isAuthenticated || token == null) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: 'AuthInterceptor: User not authenticated',
        ),
      );
      return;
    }

    options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    /* The session ended on the server (expired, or "logout from every device" on another device):
       every next request would fail, so the user is asked to log in again. The library stays */
    final isTokenRefused = err.response?.statusCode == 401;
    if (isTokenRefused && _requiresAuthentication(err.requestOptions)) {
      authManager.logout();
    }

    handler.next(err);
  }

  /// Whether the request must carry the JWT. All of them do, except the ones of the login.
  bool _requiresAuthentication(RequestOptions options) {
    return options.extra['authenticated'] != false;
  }
}
