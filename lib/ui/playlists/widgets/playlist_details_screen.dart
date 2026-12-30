import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_actions_sheet.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_selection_scaffold.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_tile.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/ui/widgets/collection_header.dart';
import 'package:anthos_app/ui/core/ui/widgets/confirm_dialog.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:anthos_app/ui/core/ui/widgets/text_input_dialog.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:anthos_app/ui/core/view_models/track_selection.dart';
import 'package:anthos_app/ui/playlists/view_models/playlists_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _PlaylistAction { rename, delete }

/// A playlist: its tracks, in the order the user chose, which a handle changes.
class PlaylistDetailsScreen extends ConsumerWidget {
  const PlaylistDetailsScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(playableLibraryProvider);
    final playlist = library.playlist(playlistId);

    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.queue_music_outlined,
          title: 'Playlist introuvable',
          message: 'Elle a peut-être été supprimée depuis un autre appareil.',
        ),
      );
    }

    final tracks = library.tracksOfPlaylist(playlistId);

    return TrackSelectionScaffold(
      playlistId: playlistId,
      shownTracks: tracks,
      appBar: AppBar(
        actions: [if (!playlist.isFavorites) _PlaylistMenu(playlist: playlist)],
      ),
      bodyBuilder: (selection) => _PlaylistContent(
        playlist: playlist,
        tracks: tracks,
        selection: selection,
      ),
    );
  }
}

class _PlaylistContent extends ConsumerWidget {
  const _PlaylistContent({
    required this.playlist,
    required this.tracks,
    required this.selection,
  });

  final Playlist playlist;
  final List<Track> tracks;
  final TrackSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = PlaybackSource.playlist(playlist.id);
    final header = CollectionHeader(
      picture: Icon(
        playlist.isFavorites
            ? Icons.favorite_rounded
            : Icons.queue_music_rounded,
        size: 120,
        color: playlist.isFavorites ? AnthosColors.magenta : AnthosColors.lilac,
      ),
      title: playlist.name,
      subtitle: null,
      tracks: tracks,
      source: source,
    );

    if (tracks.isEmpty) {
      return ListView(
        children: [
          header,
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              playlist.isFavorites
                  ? 'Touchez le cœur d\'un titre pour l\'ajouter à vos favoris.'
                  : 'Ajoutez des titres depuis leur menu, avec « Ajouter à une playlist ».',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }

    return ReorderableListView.builder(
      header: header,
      itemExtent: trackTileHeight,
      buildDefaultDragHandles: false,
      itemCount: tracks.length,
      onReorderItem: (oldIndex, newIndex) {
        ref
            .read(playlistsViewModelProvider)
            .moveTrack(playlist.id, tracks, oldIndex, newIndex);
      },
      itemBuilder: (_, index) {
        final track = tracks[index];

        return TrackTile(
          key: ValueKey(track.fingerprint),
          track: track,
          selection: selection,
          onTap: () => ref.read(trackActionsProvider).play(track, source),
          onMoreTap: () =>
              showTrackActions(context, ref, track, playlistId: playlist.id),
          trailing: ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.drag_handle_rounded),
            ),
          ),
        );
      },
    );
  }
}

class _PlaylistMenu extends ConsumerWidget {
  const _PlaylistMenu({required this.playlist});

  final Playlist playlist;

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final name = await showTextInputDialog(
      context,
      title: 'Renommer la playlist',
      label: 'Nom de la playlist',
      maximumLength: Constantes.maximumPlaylistNameLength,
      initialText: playlist.name,
      confirmLabel: 'Renommer',
    );
    if (name == null || !context.mounted) return;

    ref.read(playlistsViewModelProvider).rename(playlist.id, name);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final isConfirmed = await showConfirmDialog(
      context,
      title: 'Supprimer ${quote(playlist.name)} ?',
      message: 'La playlist est supprimée sur tous vos appareils. Ses titres restent dans la bibliothèque.',
    );
    if (!isConfirmed || !context.mounted) return;

    ref.read(playlistsViewModelProvider).delete(playlist.id);
    context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<_PlaylistAction>(
      tooltip: 'Plus d\'actions',
      onSelected: (action) => switch (action) {
        _PlaylistAction.rename => _rename(context, ref),
        _PlaylistAction.delete => _delete(context, ref),
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: _PlaylistAction.rename, child: Text('Renommer')),
        PopupMenuItem(value: _PlaylistAction.delete, child: Text('Supprimer')),
      ],
    );
  }
}
