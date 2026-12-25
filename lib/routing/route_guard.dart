import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/routing/routes.dart';

/* Pages of the login, useless once logged in */
const Set<String> _loginRoutes = {AppRoutes.login, AppRoutes.codeEntry};

/// Decides where to send the user from its session. Returns null when it can stay on [location].
/// [isLoginRequired] is true on the web, which plays the music of the server only: on the devices
/// the account is optional, and the login pages are opened from the settings.
String? resolveRedirect({
  required AuthStatus authStatus,
  required String location,
  required bool isLoginRequired,
}) {
  final isLoginRoute = _loginRoutes.contains(location);

  return switch (authStatus) {
    AuthStatus.unknown => null,
    AuthStatus.unauthenticated =>
      isLoginRequired && !isLoginRoute ? AppRoutes.login : null,
    AuthStatus.authenticated =>
      !isLoginRoute
          ? null
          : isLoginRequired
          ? AppRoutes.library
          : AppRoutes.settings,
  };
}
