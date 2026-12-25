import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The heart that adds a track to the favourites, or removes it.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.track, this.size = 24});

  final Track track;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(
      playableLibraryProvider.select(
        (library) => library.isFavorite(track.fingerprint),
      ),
    );

    return IconButton(
      onPressed: () {
        ref
            .read(trackActionsProvider)
            .setFavorite(track, isFavorite: !isFavorite);
      },
      tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
      iconSize: size,
      icon: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isFavorite ? AnthosColors.magenta : null,
      ),
    );
  }
}
