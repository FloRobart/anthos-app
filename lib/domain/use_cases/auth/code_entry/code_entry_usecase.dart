import 'package:anthos_app/data/repositories/auth/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [CodeEntryUseCase].
final codeEntryUseCaseProvider = Provider<CodeEntryUseCase>((ref) {
  return CodeEntryUseCase(authRepository: ref.read(authRepositoryProvider));
});

/// Use case of the code received by email.
class CodeEntryUseCase {
  CodeEntryUseCase({required this.authRepository});

  final AuthRepository authRepository;

  /// The email the code was sent to.
  String? get getEmail => authRepository.getEmail();

  /// Checks the code, then opens the session.
  Future<void> verifyCode(String code) {
    return authRepository.confirmLoginCode(code);
  }

  /// Sends a new code to the same email address.
  Future<void> resendCode() async {
    final email = authRepository.getEmail();
    if (email == null) throw StateError('No email to send the code to');

    await authRepository.requestLoginCode(email);
  }
}
