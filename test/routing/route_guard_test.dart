import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/routing/route_guard.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('on the web, where the music comes from the server', () {
    test('sends a user without session to the login', () {
      expect(
        resolveRedirect(
          authStatus: AuthStatus.unauthenticated,
          location: AppRoutes.albums,
          isLoginRequired: true,
        ),
        AppRoutes.login,
      );
    });

    test('sends a logged in user from the login to the music', () {
      expect(
        resolveRedirect(
          authStatus: AuthStatus.authenticated,
          location: AppRoutes.codeEntry,
          isLoginRequired: true,
        ),
        AppRoutes.library,
      );
    });
  });

  group('on the devices, where the account is optional', () {
    test('lets a user without session use the application', () {
      expect(
        resolveRedirect(
          authStatus: AuthStatus.unauthenticated,
          location: AppRoutes.library,
          isLoginRequired: false,
        ),
        isNull,
      );
    });

    test('sends a logged in user from the login back to the settings', () {
      expect(
        resolveRedirect(
          authStatus: AuthStatus.authenticated,
          location: AppRoutes.login,
          isLoginRequired: false,
        ),
        AppRoutes.settings,
      );
    });
  });
}
