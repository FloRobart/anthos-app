import 'package:anthos_app/domain/use_cases/auth/login/login_usecase.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [LoginViewModel].
final loginViewModelProvider = Provider<LoginViewModel>((ref) {
  return LoginViewModel(loginUseCase: ref.read(loginUseCaseProvider));
});

/// The request of a login code, sent by email.
class LoginViewModel {
  LoginViewModel({required this.loginUseCase});

  final LoginUseCase loginUseCase;

  /// The email of the last login, offered again.
  String? get getEmail => loginUseCase.getEmail;

  /// Asks FlorAccess to send a login code. Returns false when the request failed.
  Future<bool> requestLoginCode(String email) async {
    try {
      await loginUseCase.loginRequest(email.trim());
      return true;
    } catch (error) {
      debugPrint('Login request failed: $error');
      return false;
    }
  }
}
