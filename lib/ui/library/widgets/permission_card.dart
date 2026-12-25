import 'package:anthos_app/ui/library/view_models/library_permission_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Asks for the permission to read the music of the phone, when it is missing.
class PermissionCard extends ConsumerWidget {
  const PermissionCard({super.key});

  Future<void> _requestPermission(BuildContext context, WidgetRef ref) async {
    await ref.read(libraryPermissionViewModelProvider).requestPermission();
    if (!context.mounted) return;

    ref.invalidate(isAudioPermissionMissingProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPermissionMissing =
        ref.watch(isAudioPermissionMissingProvider).value ?? false;
    if (!isPermissionMissing) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Accès à vos musiques', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text(
              'Anthos lit les musiques enregistrées sur ce téléphone. Autorisez l\'accès à vos '
              'fichiers audio pour les retrouver ici.',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _requestPermission(context, ref),
              icon: const Icon(Icons.library_music_rounded),
              label: const Text('Autoriser l\'accès'),
            ),
          ],
        ),
      ),
    );
  }
}
