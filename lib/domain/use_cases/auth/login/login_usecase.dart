import 'package:anthos_app/data/repositories/auth/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [LoginUseCase].
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(authRepository: ref.read(authRepositoryProvider));
});

/// Use case of the login request: the email the code is sent to.
class LoginUseCase {
  LoginUseCase({required this.authRepository});

  final AuthRepository authRepository;

  String? get getEmail => authRepository.getEmail();

  Future<void> loginRequest(String email) {
    return authRepository.requestLoginCode(email);
  }
}
