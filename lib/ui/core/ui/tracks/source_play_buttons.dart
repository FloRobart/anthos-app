import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Plays a source at random, by the frequency of its tracks, or in order.
class SourcePlayButtons extends ConsumerWidget {
  const SourcePlayButtons({
    super.key,
    required this.source,
    required this.isEnabled,
  });

  final PlaybackSource source;
  final bool isEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackActions = ref.read(trackActionsProvider);

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: isEnabled
                ? () => trackActions.playSource(source, isShuffleEnabled: true)
                : null,
            icon: const Icon(Icons.shuffle_rounded),
            label: const Text('Aléatoire'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isEnabled
                ? () => trackActions.playSource(source, isShuffleEnabled: false)
                : null,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 48),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Dans l\'ordre'),
          ),
        ),
      ],
    );
  }
}
