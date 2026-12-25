import 'package:anthos_app/config/shared_preferences_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepositoryLocal {
  const AuthRepositoryLocal({required this.preferences});

  final SharedPreferences preferences;

  /// Saves the email, for the confirmation of the code and the next login.
  Future<void> saveEmail(String email) async {
    await preferences.setString(SharedPreferencesKeys.userEmail, email);
  }

  String? getEmail() => preferences.getString(SharedPreferencesKeys.userEmail);

  /// Saves the token that goes with the code sent by email.
  Future<void> saveLoginToken(String token) async {
    await preferences.setString(SharedPreferencesKeys.loginToken, token);
  }

  String? getLoginToken() {
    return preferences.getString(SharedPreferencesKeys.loginToken);
  }

  /// Deletes the token of the code, once used to log in.
  Future<void> deleteLoginToken() async {
    await preferences.remove(SharedPreferencesKeys.loginToken);
  }
}
