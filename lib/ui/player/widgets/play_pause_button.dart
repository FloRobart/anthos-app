import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Plays or pauses the playback. Large, it is the round button of the player, in the gradient of
/// the logo.
class PlayPauseButton extends ConsumerWidget {
  const PlayPauseButton({super.key, this.isLarge = false});

  final bool isLarge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(isPlayingProvider);
    final controller = ref.read(playbackControllerProvider);
    final icon = Icon(
      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
      color: isLarge ? AnthosColors.white : null,
    );
    final tooltip = isPlaying ? 'Pause' : 'Lecture';
    final onPressed = isPlaying ? controller.pause : controller.play;

    if (!isLarge) {
      return IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        iconSize: 32,
        icon: icon,
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AnthosColors.brandGradient,
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        iconSize: 40,
        padding: const EdgeInsets.all(18),
        icon: icon,
      ),
    );
  }
}
