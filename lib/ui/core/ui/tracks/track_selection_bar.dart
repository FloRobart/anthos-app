import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/ui/tracks/frequency_button.dart';
import 'package:anthos_app/ui/core/ui/tracks/playlist_picker_sheet.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/ui/utils/show_message.dart';
import 'package:anthos_app/ui/core/ui/widgets/confirm_dialog.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/* On a wide screen, the buttons stay close to each other */
const double _maximumWidth = 480;

/// The actions of the menu, less used than the ones of the buttons.
enum _SelectionAction { playNext, addToUpNext, removeFromPlaylist, hide }

/// The actions on all the selected [tracks]. The frequency can be changed several times in a row;
/// the other actions end the selection, with [onDone].
class TrackSelectionBar extends ConsumerWidget {
  const TrackSelectionBar({
    super.key,
    required this.tracks,
    required this.playlistId,
    required this.onDone,
  });

  final List<Track> tracks;

  /// The playlist the tracks are shown in, which offers to remove them.
  final String? playlistId;
  final VoidCallback onDone;

  String get _trackCountLabel => pluralize(tracks.length, 'titre', 'titres');

  void _setFavorite(
    BuildContext context,
    WidgetRef ref, {
    required bool isFavorite,
  }) {
    ref.read(trackActionsProvider).setFavorite(tracks, isFavorite: isFavorite);
    showMessage(
      context,
      isFavorite
          ? '$_trackCountLabel dans vos favoris'
          : '$_trackCountLabel hors de vos favoris',
    );
    onDone();
  }

  Future<void> _addToPlaylist(BuildContext context, WidgetRef ref) async {
    final isAdded = await addToChosenPlaylist(context, ref, tracks);
    if (isAdded && context.mounted) onDone();
  }

  Future<void> _runAction(
    BuildContext context,
    WidgetRef ref,
    _SelectionAction action,
  ) async {
    final trackActions = ref.read(trackActionsProvider);

    switch (action) {
      case _SelectionAction.playNext:
        trackActions.playNext(tracks);
        showMessage(context, 'À lire ensuite : $_trackCountLabel');
        onDone();
      case _SelectionAction.addToUpNext:
        trackActions.addToUpNext(tracks);
        showMessage(context, 'Dans la file d\'attente : $_trackCountLabel');
        onDone();
      case _SelectionAction.removeFromPlaylist:
        _removeFromPlaylist(trackActions);
      case _SelectionAction.hide:
        await _hide(context, trackActions);
    }
  }

  void _removeFromPlaylist(TrackActions trackActions) {
    final playlistId = this.playlistId;
    if (playlistId == null) return;

    trackActions.removeFromPlaylist(playlistId, tracks);
    onDone();
  }

  /// Hides the tracks on every device, after a confirmation.
  Future<void> _hide(BuildContext context, TrackActions trackActions) async {
    final isConfirmed = await showConfirmDialog(
      context,
      title: 'Masquer $_trackCountLabel ?',
      message:
          'La sélection disparaît de la bibliothèque et de la lecture aléatoire, sur tous vos '
          'appareils, et ses copies sur le serveur sont supprimées. Les fichiers restent sur cet '
          'appareil : vous pourrez les afficher à nouveau depuis les réglages.',
      confirmLabel: 'Masquer',
    );
    if (!isConfirmed || !context.mounted) return;

    trackActions.setHidden(tracks, isHidden: true);
    showMessage(
      context,
      'Masqué : $_trackCountLabel',
      action: SnackBarAction(
        label: 'Annuler',
        onPressed: () => trackActions.setHidden(tracks, isHidden: false),
      ),
    );
    onDone();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: AnthosColors.surfaceHigh,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maximumWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ..._buildFrequencyButtons(ref),
                  _buildFavoriteButton(context, ref),
                  IconButton(
                    onPressed: () => _addToPlaylist(context, ref),
                    tooltip: 'Ajouter à une playlist',
                    icon: const Icon(Icons.playlist_add_rounded),
                  ),
                  _buildMenu(context, ref),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// "−" and "+", greyed out once every track has reached the bound.
  List<Widget> _buildFrequencyButtons(WidgetRef ref) {
    final trackActions = ref.read(trackActionsProvider);
    final isMinimum = tracks.every(
      (track) => WeightLevel.isMinimum(track.weightLevel),
    );
    final isMaximum = tracks.every(
      (track) => WeightLevel.isMaximum(track.weightLevel),
    );

    return [
      FrequencyButton(
        icon: Icons.remove_rounded,
        color: AnthosColors.frequencyDown,
        tooltip: 'Moins souvent',
        onPressed: isMinimum
            ? null
            : () => trackActions.changeFrequencies(tracks, -1),
      ),
      FrequencyButton(
        icon: Icons.add_rounded,
        color: AnthosColors.frequencyUp,
        tooltip: 'Plus souvent',
        onPressed: isMaximum
            ? null
            : () => trackActions.changeFrequencies(tracks, 1),
      ),
    ];
  }

  /// Adds the tracks to the favourites, or removes them when they are all in it.
  Widget _buildFavoriteButton(BuildContext context, WidgetRef ref) {
    final areAllFavorites = ref.watch(
      playableLibraryProvider.select(
        (library) =>
            tracks.every((track) => library.isFavorite(track.fingerprint)),
      ),
    );

    return IconButton(
      onPressed: () => _setFavorite(context, ref, isFavorite: !areAllFavorites),
      tooltip: areAllFavorites ? 'Retirer des favoris' : 'Ajouter aux favoris',
      icon: Icon(
        areAllFavorites
            ? Icons.favorite_rounded
            : Icons.favorite_border_rounded,
        color: areAllFavorites ? AnthosColors.magenta : null,
      ),
    );
  }

  Widget _buildMenu(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<_SelectionAction>(
      tooltip: 'Plus d\'actions',
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => _runAction(context, ref, action),
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: _SelectionAction.playNext,
          child: Text('Lire ensuite'),
        ),
        const PopupMenuItem(
          value: _SelectionAction.addToUpNext,
          child: Text('Ajouter à la file d\'attente'),
        ),
        if (playlistId != null)
          const PopupMenuItem(
            value: _SelectionAction.removeFromPlaylist,
            child: Text('Retirer de la playlist'),
          ),
        const PopupMenuItem(
          value: _SelectionAction.hide,
          child: Text('Masquer'),
        ),
      ],
    );
  }
}
