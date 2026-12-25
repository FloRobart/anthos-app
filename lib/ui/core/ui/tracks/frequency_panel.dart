import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:anthos_app/ui/core/view_models/track_frequency.dart';
import 'package:anthos_app/utils/frequency_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The heart of Anthos: "−" and "+" change how often the track comes in the random playback.
/// Each press multiplies or divides its chances by 1.25, as many times as the user wants, within
/// bounds that keep every track playable without any of them taking all the chances.
class FrequencyPanel extends ConsumerWidget {
  const FrequencyPanel({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frequency = ref.watch(trackFrequencyProvider(track.fingerprint));
    if (frequency == null) return const SizedBox.shrink();

    final trackActions = ref.read(trackActionsProvider);

    return Row(
      children: [
        _FrequencyButton(
          icon: Icons.remove_rounded,
          color: AnthosColors.frequencyDown,
          tooltip: 'Moins souvent',
          onPressed: frequency.isMinimum
              ? null
              : () => trackActions.changeFrequency(track, -1),
        ),
        Expanded(child: _FrequencyDescription(frequency: frequency)),
        _FrequencyButton(
          icon: Icons.add_rounded,
          color: AnthosColors.frequencyUp,
          tooltip: 'Plus souvent',
          onPressed: frequency.isMaximum
              ? null
              : () => trackActions.changeFrequency(track, 1),
        ),
      ],
    );
  }
}

class _FrequencyDescription extends StatelessWidget {
  const _FrequencyDescription({required this.frequency});

  final TrackFrequency frequency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Fréquence ${formatWeightLevel(frequency.level)}',
          style: theme.textTheme.titleMedium,
        ),
        Text(
          [
            formatWeightMultiplier(frequency.level),
            ?_describeProbability(),
          ].join(' · '),
          textAlign: TextAlign.center,
          style: mutedStyle,
        ),
        if (frequency.isMinimum) Text('Minimum atteint', style: mutedStyle),
        if (frequency.isMaximum) Text('Maximum atteint', style: mutedStyle),
      ],
    );
  }

  /// "4,2 % dans la lecture": the chance of the track of coming next.
  String? _describeProbability() {
    final probability = frequency.probability;
    if (probability == null) return null;

    final pool = frequency.isInCurrentSource
        ? 'dans la lecture'
        : 'dans la bibliothèque';
    return '${formatProbability(probability)} $pool';
  }
}

class _FrequencyButton extends StatelessWidget {
  const _FrequencyButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: 28,
      style: IconButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.18),
        foregroundColor: color,
        minimumSize: const Size.square(52),
      ),
      icon: Icon(icon),
    );
  }
}
