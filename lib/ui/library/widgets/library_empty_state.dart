import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// What the library shows without any track: where the music comes from, on each platform.
class LibraryEmptyState extends StatelessWidget {
  const LibraryEmptyState({super.key, required this.isSearching});

  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    if (isSearching) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Aucun résultat',
        message:
            'Aucun titre, artiste ou album ne correspond à cette recherche.',
      );
    }

    if (kIsWeb) {
      return const EmptyState(
        icon: Icons.cloud_upload_outlined,
        title: 'Aucune musique sur le serveur',
        message:
            'Ouvrez Anthos sur votre téléphone ou votre ordinateur, connecté au même compte : '
            'vos musiques y seront envoyées sur le serveur, puis écoutables ici.',
      );
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return const EmptyState(
        icon: Icons.library_music_outlined,
        title: 'Aucune musique',
        message:
            'Les musiques enregistrées sur ce téléphone apparaîtront ici. Connectez-vous pour '
            'retrouver aussi celles de vos autres appareils.',
      );
    }

    return EmptyState(
      icon: Icons.folder_open_rounded,
      title: 'Aucune musique',
      message:
          'Anthos cherche vos musiques dans votre dossier « Musique ». Choisissez d\'autres '
          'dossiers dans les réglages.',
      action: FilledButton.icon(
        onPressed: () => context.push(AppRoutes.settings),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text('Choisir mes dossiers'),
      ),
    );
  }
}
