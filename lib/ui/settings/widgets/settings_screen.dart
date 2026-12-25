import 'package:anthos_app/ui/settings/widgets/about_section.dart';
import 'package:anthos_app/ui/settings/widgets/account_section.dart';
import 'package:anthos_app/ui/settings/widgets/library_section.dart';
import 'package:anthos_app/ui/settings/widgets/playback_section.dart';
import 'package:flutter/material.dart';

/// The settings: the account, the library, the playback, and about Anthos.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: const [
              AccountSection(),
              LibrarySection(),
              PlaybackSection(),
              AboutSection(),
            ],
          ),
        ),
      ),
    );
  }
}
