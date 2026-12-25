import 'package:anthos_app/config/app_config.dart';
import 'package:anthos_app/config/assets.dart';
import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/ui/settings/widgets/settings_section.dart';
import 'package:flutter/material.dart';

/// How the frequencies work, the version and the licence.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  void _showFrequencyHelp(BuildContext context) {
    final maximumShare = (Constantes.maximumTrackProbability * 100).round();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Les fréquences'),
        content: Text(
          'Chaque appui sur + multiplie par 1,25 les chances d\'un titre d\'être tiré dans la '
          'lecture aléatoire ; chaque appui sur − les divise par 1,25.\n\n'
          'Une fréquence va de ${WeightLevel.minimum} à +${WeightLevel.maximum} : aucun titre ne '
          'tombe à 0 %, et aucun ne prend plus de $maximumShare % des chances, pour que la '
          'lecture reste variée.\n\n'
          'Les derniers titres écoutés ne reviennent pas tout de suite.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'À propos',
      children: [
        ListTile(
          leading: const Icon(Icons.help_outline_rounded),
          title: const Text('Comment marchent les fréquences ?'),
          onTap: () => _showFrequencyHelp(context),
        ),
        ListTile(
          leading: const Icon(Icons.info_outline_rounded),
          title: Text(AppConfig.appName),
          subtitle: Text(
            'Version ${AppConfig.appVersion} · logiciel libre sous licence GPL-3.0',
          ),
          onTap: () => showLicensePage(
            context: context,
            applicationName: AppConfig.appName,
            applicationVersion: AppConfig.appVersion,
            applicationIcon: Padding(
              padding: const EdgeInsets.all(12),
              child: Image.asset(Assets.logo, width: 64, height: 64),
            ),
          ),
        ),
      ],
    );
  }
}
