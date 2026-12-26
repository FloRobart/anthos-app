import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Turns the random playback on or off.
class ShuffleButton extends ConsumerWidget {
  const ShuffleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isShuffleEnabled = ref.watch(
      queueSnapshotProvider.select((queue) => queue.isShuffleEnabled),
    );

    return IconButton(
      onPressed: () {
        ref
            .read(playbackControllerProvider)
            .setShuffleEnabled(!isShuffleEnabled);
      },
      tooltip: isShuffleEnabled
          ? 'Lecture aléatoire activée'
          : 'Lecture dans l\'ordre',
      icon: Icon(
        Icons.shuffle_rounded,
        color: isShuffleEnabled ? AnthosColors.cyan : AnthosColors.mutedText,
      ),
    );
  }
}

/// Goes from no repeat, to the repeat of the source, to the repeat of the track.
class RepeatButton extends ConsumerWidget {
  const RepeatButton({super.key});

  static PlaybackRepeatMode _nextMode(PlaybackRepeatMode repeatMode) {
    return switch (repeatMode) {
      PlaybackRepeatMode.off => PlaybackRepeatMode.all,
      PlaybackRepeatMode.all => PlaybackRepeatMode.one,
      PlaybackRepeatMode.one => PlaybackRepeatMode.off,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repeatMode = ref.watch(
      queueSnapshotProvider.select((queue) => queue.repeatMode),
    );

    return IconButton(
      onPressed: () {
        ref
            .read(playbackControllerProvider)
            .setRepeatMode(_nextMode(repeatMode));
      },
      tooltip: switch (repeatMode) {
        PlaybackRepeatMode.off => 'Répétition désactivée',
        PlaybackRepeatMode.all => 'Répéter la lecture',
        PlaybackRepeatMode.one => 'Répéter le titre',
      },
      icon: Icon(
        repeatMode == PlaybackRepeatMode.one
            ? Icons.repeat_one_rounded
            : Icons.repeat_rounded,
        color: repeatMode == PlaybackRepeatMode.off
            ? AnthosColors.mutedText
            : AnthosColors.cyan,
      ),
    );
  }
}
