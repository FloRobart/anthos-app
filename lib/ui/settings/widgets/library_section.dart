import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/data/services/scan/library_scan_service.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/library/view_models/library_permission_viewmodel.dart';
import 'package:anthos_app/ui/settings/view_models/settings_viewmodel.dart';
import 'package:anthos_app/ui/settings/widgets/settings_section.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The music folders scanned by a computer, read again each time the settings open.
final _musicFoldersProvider = FutureProvider.autoDispose<List<String>>((ref) {
  ref.watch(appSettingsProvider.select((settings) => settings.musicFolders));
  return readMusicFolders(ref.read(settingsRepositoryProvider));
});

/// Where the music of the device comes from, and the tracks hidden by the user.
class LibrarySection extends ConsumerWidget {
  const LibrarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hiddenTrackCount = ref.watch(
      playableLibraryProvider.select((library) => library.hiddenTracks.length),
    );
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final isComputer = !kIsWeb && !isAndroid;

    return SettingsSection(
      title: 'Bibliothèque',
      children: [
        if (isAndroid) const _PermissionTile(),
        if (isComputer) const _MusicFoldersTiles(),
        if (!kIsWeb)
          ListTile(
            leading: const Icon(Icons.manage_search_rounded),
            title: const Text('Rechercher de nouvelles musiques'),
            onTap: ref.read(settingsViewModelProvider).refreshLibrary,
          ),
        ListTile(
          leading: const Icon(Icons.visibility_off_outlined),
          title: const Text('Titres masqués'),
          subtitle: Text(hiddenTrackCount == 0 ? 'Aucun' : '$hiddenTrackCount'),
          onTap: () => context.push(AppRoutes.hiddenTracks),
        ),
      ],
    );
  }
}

class _PermissionTile extends ConsumerWidget {
  const _PermissionTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPermissionMissing =
        ref.watch(isAudioPermissionMissingProvider).value ?? false;

    return ListTile(
      leading: const Icon(Icons.library_music_outlined),
      title: const Text('Accès aux musiques du téléphone'),
      subtitle: Text(
        isPermissionMissing
            ? 'Non autorisé : touchez pour autoriser'
            : 'Autorisé',
      ),
      onTap: isPermissionMissing
          ? () async {
              await ref
                  .read(libraryPermissionViewModelProvider)
                  .requestPermission();
              if (!context.mounted) return;

              ref.invalidate(isAudioPermissionMissingProvider);
            }
          : null,
    );
  }
}

class _MusicFoldersTiles extends ConsumerWidget {
  const _MusicFoldersTiles();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(_musicFoldersProvider).value ?? const [];
    final viewModel = ref.read(settingsViewModelProvider);

    return Column(
      children: [
        for (final folder in folders)
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(folder, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              onPressed: () => viewModel.removeMusicFolder(folder),
              tooltip: 'Retirer ce dossier',
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ListTile(
          leading: const Icon(Icons.create_new_folder_outlined),
          title: const Text('Ajouter un dossier de musique'),
          onTap: viewModel.addMusicFolder,
        ),
      ],
    );
  }
}
