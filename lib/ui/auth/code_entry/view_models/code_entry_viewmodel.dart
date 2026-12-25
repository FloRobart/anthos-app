import 'package:anthos_app/domain/use_cases/auth/code_entry/code_entry_usecase.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [CodeEntryViewModel].
final codeEntryViewModelProvider = Provider<CodeEntryViewModel>((ref) {
  return CodeEntryViewModel(
    codeEntryUseCase: ref.read(codeEntryUseCaseProvider),
  );
});

/// The check of the login code received by email.
class CodeEntryViewModel {
  CodeEntryViewModel({required this.codeEntryUseCase});

  final CodeEntryUseCase codeEntryUseCase;

  /// The email the code was sent to.
  String? get getEmail => codeEntryUseCase.getEmail;

  /// Checks the code and opens the session. Returns false when the code is wrong or expired.
  Future<bool> verifyCode(String code) async {
    try {
      await codeEntryUseCase.verifyCode(normalizeLoginCode(code));
      return true;
    } catch (error) {
      debugPrint('Code verification failed: $error');
      return false;
    }
  }

  /// Sends a new code. Returns false when the sending failed.
  Future<bool> resendCode() async {
    try {
      await codeEntryUseCase.resendCode();
      return true;
    } catch (error) {
      debugPrint('Code sending failed: $error');
      return false;
    }
  }
}

/// Removes the spaces of a login code and writes it in capitals, as in the email.
String normalizeLoginCode(String code) {
  return code.replaceAll(RegExp(r'\s+'), '').toUpperCase();
}
