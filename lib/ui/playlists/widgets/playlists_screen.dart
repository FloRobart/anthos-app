import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/ui/widgets/text_input_dialog.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/playlists/view_models/playlists_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The playlists, the favourites first.
class PlaylistsScreen extends ConsumerWidget {
  const PlaylistsScreen({super.key});

  Future<void> _createPlaylist(BuildContext context, WidgetRef ref) async {
    final name = await showTextInputDialog(
      context,
      title: 'Nouvelle playlist',
      label: 'Nom de la playlist',
      maximumLength: Constantes.maximumPlaylistNameLength,
      confirmLabel: 'Créer',
    );
    if (name == null || !context.mounted) return;

    final playlistId = ref.read(playlistsViewModelProvider).create(name);
    await context.push(AppRoutes.playlistDetailsOf(playlistId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(playableLibraryProvider);
    final playlists = library.playlists;

    return Scaffold(
      appBar: AppBar(title: const Text('Playlists')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createPlaylist(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouvelle playlist'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 96),
        itemExtent: 72,
        itemCount: playlists.length,
        itemBuilder: (_, index) {
          final playlist = playlists[index];

          return _PlaylistTile(
            playlist: playlist,
            trackCount: library.tracksOfPlaylist(playlist.id).length,
          );
        },
      ),
    );
  }
}

class _PlaylistTile extends StatelessWidget {
  const _PlaylistTile({required this.playlist, required this.trackCount});

  final Playlist playlist;
  final int trackCount;

  @override
  Widget build(BuildContext context) {
    final iconColor = playlist.isFavorites
        ? AnthosColors.magenta
        : AnthosColors.lilac;

    return ListTile(
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          playlist.isFavorites
              ? Icons.favorite_rounded
              : Icons.queue_music_rounded,
          color: iconColor,
        ),
      ),
      title: Text(playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(pluralize(trackCount, 'titre', 'titres')),
      onTap: () => context.push(AppRoutes.playlistDetailsOf(playlist.id)),
    );
  }
}
