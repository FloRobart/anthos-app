import 'package:anthos_app/ui/auth/login/widgets/login_form.dart';
import 'package:anthos_app/ui/auth/login/widgets/login_header.dart';
import 'package:anthos_app/ui/auth/widgets/auth_base.dart';
import 'package:flutter/material.dart';

/// The login with a FlorAccess account: an email address is enough.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthBase(
      title: 'Bienvenue sur Anthos',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [LoginHeader(), SizedBox(height: 28), LoginForm()],
      ),
    );
  }
}
