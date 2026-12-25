import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/auth/login/view_models/login_viewmodel.dart';
import 'package:anthos_app/ui/core/ui/forms/form_validators.dart';
import 'package:anthos_app/ui/core/ui/forms/submit_button.dart';
import 'package:anthos_app/ui/core/ui/utils/show_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The email address the login code is sent to.
class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController = TextEditingController(
    text: ref.read(loginViewModelProvider).getEmail ?? '',
  );
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// Asks for the login code, then goes to the page where it is typed.
  Future<void> _requestLoginCode() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final viewModel = ref.read(loginViewModelProvider);
    final isCodeSent = await viewModel.requestLoginCode(_emailController.text);
    if (!mounted) return;

    setState(() => _isSubmitting = false);
    if (!isCodeSent) {
      showMessage(
        context,
        'Échec de la connexion. Vérifiez l\'adresse email et réessayez.',
      );
      return;
    }

    await context.push(AppRoutes.codeEntry);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _emailController,
              enabled: !_isSubmitting,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _requestLoginCode(),
              autofillHints: const [AutofillHints.email],
              validator: validateEmail,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'Entrez votre adresse email',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
            ),
            const SizedBox(height: 16),
            SubmitButton(
              onPressed: _requestLoginCode,
              label: 'Se connecter / S\'inscrire',
              isLoading: _isSubmitting,
            ),
          ],
        ),
      ),
    );
  }
}
