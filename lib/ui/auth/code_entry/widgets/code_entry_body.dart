import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/auth/code_entry/view_models/code_entry_viewmodel.dart';
import 'package:anthos_app/ui/core/ui/forms/submit_button.dart';
import 'package:anthos_app/ui/core/ui/utils/show_message.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The code received by email, with the sending of a new code and the change of address.
class CodeEntryBody extends ConsumerStatefulWidget {
  const CodeEntryBody({super.key});

  @override
  ConsumerState<CodeEntryBody> createState() => _CodeEntryBodyState();
}

class _CodeEntryBodyState extends ConsumerState<CodeEntryBody> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isSubmitting = false;
  bool _isResending = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  /// Checks the code. Once logged in, the web opens the music, and the devices their settings,
  /// where the synchronisation was asked for.
  Future<void> _verifyCode() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _isSubmitting = true);
    final isCodeValid = await ref
        .read(codeEntryViewModelProvider)
        .verifyCode(_codeController.text);
    if (!mounted) return;

    setState(() => _isSubmitting = false);
    if (!isCodeValid) {
      showMessage(
        context,
        'Code incorrect ou expiré. Vérifiez le dernier email reçu.',
      );
      return;
    }

    context.go(kIsWeb ? AppRoutes.library : AppRoutes.settings);
  }

  /// Sends a new code to the same address.
  Future<void> _resendCode() async {
    setState(() => _isResending = true);
    final isCodeSent = await ref.read(codeEntryViewModelProvider).resendCode();
    if (!mounted) return;

    setState(() => _isResending = false);
    _codeController.clear();
    showMessage(
      context,
      isCodeSent
          ? 'Un nouveau code vous a été envoyé.'
          : 'Impossible d\'envoyer un nouveau code. Réessayez.',
    );
  }

  void _changeEmail() {
    if (context.canPop()) {
      context.pop();
      return;
    }

    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final email = ref.read(codeEntryViewModelProvider).getEmail;
    final isBusy = _isSubmitting || _isResending;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Entrez le code de vérification reçu par email${email == null ? '' : ' à :'}',
            textAlign: TextAlign.center,
          ),
          if (email != null)
            Text(
              email,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _codeController,
            enabled: !isBusy,
            autofocus: true,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            maxLength: Constantes.loginCodeLength,
            inputFormatters: const [_LoginCodeInputFormatter()],
            onFieldSubmitted: (_) => _verifyCode(),
            style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 8),
            validator: _validateLoginCode,
            decoration: const InputDecoration(
              labelText: 'Code de vérification',
              hintText: 'ABC123',
              counterText: '',
            ),
          ),
          const SizedBox(height: 20),
          SubmitButton(
            onPressed: _verifyCode,
            label: 'Vérifier',
            isLoading: _isSubmitting,
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: isBusy ? null : _resendCode,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Je n\'ai pas reçu le code'),
          ),
          TextButton.icon(
            onPressed: isBusy ? null : _changeEmail,
            icon: const Icon(Icons.alternate_email_rounded),
            label: const Text('Modifier l\'adresse email'),
          ),
        ],
      ),
    );
  }
}

/// The code has exactly the length of the ones of FlorAccess.
String? _validateLoginCode(String? value) {
  final code = normalizeLoginCode(value ?? '');
  if (code.length == Constantes.loginCodeLength) return null;

  return 'Le code contient ${Constantes.loginCodeLength} caractères';
}

/// Writes the code in capitals and keeps only letters and digits, as in the email.
class _LoginCodeInputFormatter extends TextInputFormatter {
  const _LoginCodeInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final code = newValue.text.toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );

    return TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
  }
}
