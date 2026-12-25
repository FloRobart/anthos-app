import 'package:anthos_app/ui/auth/code_entry/widgets/code_entry_body.dart';
import 'package:anthos_app/ui/auth/widgets/auth_base.dart';
import 'package:flutter/material.dart';

/// The page where the code received by email is typed.
class CodeEntryScreen extends StatelessWidget {
  const CodeEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthBase(title: 'Vérifiez votre email', body: CodeEntryBody());
  }
}
