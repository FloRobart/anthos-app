import 'package:anthos_app/domain/models/library/library_grouping.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/ui/tracks/frequency_panel.dart';
import 'package:anthos_app/ui/core/ui/tracks/playlist_picker_sheet.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/ui/utils/show_message.dart';
import 'package:anthos_app/ui/core/ui/widgets/confirm_dialog.dart';
import 'package:anthos_app/ui/core/ui/widgets/cover_image.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The actions of the sheet that close it: the screen below runs them.
enum _TrackAction {
  playNext,
  addToUpNext,
  addToPlaylist,
  toggleFavorite,
  openAlbum,
  openArtist,
  removeFromPlaylist,
  hide,
}

/// Opens the actions of [track]. [playlistId]: the playlist the track is shown in, which offers
/// to remove it.
Future<void> showTrackActions(
  BuildContext context,
  WidgetRef ref,
  Track track, {
  String? playlistId,
}) async {
  final action = await showModalBottomSheet<_TrackAction>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _TrackActionsSheet(track: track, playlistId: playlistId),
  );
  if (action == null || !context.mounted) return;

  await _runAction(context, ref, action, track, playlistId);
}

Future<void> _runAction(
  BuildContext context,
  WidgetRef ref,
  _TrackAction action,
  Track track,
  String? playlistId,
) async {
  final trackActions = ref.read(trackActionsProvider);

  switch (action) {
    case _TrackAction.playNext:
      trackActions.playNext([track]);
      showMessage(context, '${quote(track.title)} sera lu ensuite');
    case _TrackAction.addToUpNext:
      trackActions.addToUpNext([track]);
      showMessage(
        context,
        '${quote(track.title)} est ajouté à la file d\'attente',
      );
    case _TrackAction.addToPlaylist:
      await addToChosenPlaylist(context, ref, [track]);
    case _TrackAction.toggleFavorite:
      final isFavorite = ref
          .read(playableLibraryProvider)
          .isFavorite(track.fingerprint);
      trackActions.setFavorite([track], isFavorite: !isFavorite);
    /* Opened in the tab of the albums or of the artists, the page goes back to their list */
    case _TrackAction.openAlbum:
      context.go(AppRoutes.albumDetailsOf(buildAlbumKey(track)));
    case _TrackAction.openArtist:
      context.go(AppRoutes.artistDetailsOf(buildArtistKey(track)));
    case _TrackAction.removeFromPlaylist:
      if (playlistId != null) {
        trackActions.removeFromPlaylist(playlistId, [track]);
      }
    case _TrackAction.hide:
      await _hide(context, ref, track);
  }
}

/// Hides a track on every device, after a confirmation: it can be shown again from the settings.
Future<void> _hide(BuildContext context, WidgetRef ref, Track track) async {
  /* Read now: "Annuler" may be tapped once the page of the track is gone, with its ref */
  final trackActions = ref.read(trackActionsProvider);
  final isConfirmed = await showConfirmDialog(
    context,
    title: 'Masquer ${quote(track.title)} ?',
    message:
        'Le titre disparaît de la bibliothèque et de la lecture aléatoire, sur tous vos appareils, '
        'et sa copie sur le serveur est supprimée. Le fichier reste sur cet appareil : vous pourrez '
        'l\'afficher à nouveau depuis les réglages.',
    confirmLabel: 'Masquer',
  );
  if (!isConfirmed || !context.mounted) return;

  trackActions.setHidden([track], isHidden: true);
  showMessage(
    context,
    '${quote(track.title)} est masqué',
    action: SnackBarAction(
      label: 'Annuler',
      onPressed: () => trackActions.setHidden([track], isHidden: false),
    ),
  );
}

class _TrackActionsSheet extends ConsumerWidget {
  const _TrackActionsSheet({required this.track, required this.playlistId});

  final Track track;
  final String? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(playableLibraryProvider);
    final currentTrack = library.track(track.fingerprint) ?? track;
    final isFavorite = library.isFavorite(track.fingerprint);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TrackHeader(track: currentTrack),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: FrequencyPanel(track: currentTrack),
          ),
          const Divider(),
          _buildAction(
            context,
            _TrackAction.playNext,
            Icons.playlist_play_rounded,
            'Lire ensuite',
          ),
          _buildAction(
            context,
            _TrackAction.addToUpNext,
            Icons.queue_music_rounded,
            'Ajouter à la file d\'attente',
          ),
          _buildAction(
            context,
            _TrackAction.addToPlaylist,
            Icons.playlist_add_rounded,
            'Ajouter à une playlist',
          ),
          _buildAction(
            context,
            _TrackAction.toggleFavorite,
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
          ),
          if (track.album != null)
            _buildAction(
              context,
              _TrackAction.openAlbum,
              Icons.album_rounded,
              'Voir l\'album',
            ),
          _buildAction(
            context,
            _TrackAction.openArtist,
            Icons.person_rounded,
            'Voir l\'artiste',
          ),
          if (playlistId != null)
            _buildAction(
              context,
              _TrackAction.removeFromPlaylist,
              Icons.playlist_remove_rounded,
              'Retirer de la playlist',
            ),
          _buildAction(
            context,
            _TrackAction.hide,
            Icons.visibility_off_rounded,
            'Masquer',
          ),
        ],
      ),
    );
  }

  Widget _buildAction(
    BuildContext context,
    _TrackAction action,
    IconData icon,
    String label,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () => Navigator.of(context).pop(action),
    );
  }
}

class _TrackHeader extends StatelessWidget {
  const _TrackHeader({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: CoverImage(track: track, dimension: 52),
      title: Text(track.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        track.displayArtist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
