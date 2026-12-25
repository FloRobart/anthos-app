import 'dart:async';

import 'package:anthos_app/config/shared_preferences_keys.dart';
import 'package:anthos_app/data/services/auth/jwt_payload.dart';
import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The states of the session of the user.
enum AuthStatus { unknown, authenticated, unauthenticated }

/// Provides the [AuthManager], which holds the session of the user.
final authNotifierProvider = NotifierProvider<AuthManager, AuthStatus>(
  AuthManager.new,
);

/// Holds the session of the user and its JWT. The account is optional on the devices: without
/// it, the library of the device works alone.
class AuthManager extends Notifier<AuthStatus> {
  String? _jwt;
  String? _email;

  /// Reads the session from the storage, already loaded: the first screen knows it.
  @override
  AuthStatus build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    final storedJwt = preferences.getString(SharedPreferencesKeys.jwtToken);
    final payload = storedJwt == null ? null : JwtPayload.tryParse(storedJwt);

    if (storedJwt == null ||
        payload == null ||
        payload.secondsBeforeExpiration() <= 0) {
      /* A token that can no longer be used has nothing to do in the storage */
      unawaited(preferences.remove(SharedPreferencesKeys.jwtToken));
      return AuthStatus.unauthenticated;
    }

    _jwt = storedJwt;
    _email = payload.email;
    return AuthStatus.authenticated;
  }

  String? get getJwt => _jwt;

  String? get getEmail => _email;

  /// Whether the user is logged in, with a JWT that has not expired.
  bool get isAuthenticated {
    final jwt = _jwt;
    if (state != AuthStatus.authenticated || jwt == null) return false;

    final payload = JwtPayload.tryParse(jwt);
    return payload != null && payload.secondsBeforeExpiration() > 0;
  }

  /// Ends the session on this device. The library stays as it is: see AccountUseCase.logout for
  /// the logout asked by the user.
  Future<void> logout() async {
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.remove(SharedPreferencesKeys.jwtToken);
    _jwt = null;
    _email = null;
    if (ref.mounted) state = AuthStatus.unauthenticated;
  }

  /// Opens the session of a user who has just typed the code received by email.
  Future<void> login(String jwt) async {
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.setString(SharedPreferencesKeys.jwtToken, jwt);
    _jwt = jwt;
    _email = JwtPayload.tryParse(jwt)?.email;
    if (ref.mounted) state = AuthStatus.authenticated;
  }
}
