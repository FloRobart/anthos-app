import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Goes back to the track played before. Greyed out when nothing was played before.
class SkipPreviousButton extends ConsumerWidget {
  const SkipPreviousButton({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPrevious = ref.watch(hasPreviousTrackProvider);
    final controller = ref.read(playbackControllerProvider);

    return IconButton(
      onPressed: hasPrevious ? controller.skipToPrevious : null,
      tooltip: 'Titre précédent',
      iconSize: size,
      icon: const Icon(Icons.skip_previous_rounded),
    );
  }
}

/// Goes to the next track.
class SkipNextButton extends ConsumerWidget {
  const SkipNextButton({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      onPressed: ref.read(playbackControllerProvider).skipToNext,
      tooltip: 'Titre suivant',
      iconSize: size,
      icon: const Icon(Icons.skip_next_rounded),
    );
  }
}
