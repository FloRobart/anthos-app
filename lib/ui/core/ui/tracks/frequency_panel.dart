import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/ui/tracks/frequency_button.dart';
import 'package:anthos_app/ui/core/ui/widgets/change_pulse.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:anthos_app/ui/core/view_models/track_frequency.dart';
import 'package:anthos_app/utils/frequency_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/* How much bigger the frequency gets when it has just changed */
const double _pulseGrowth = 0.35;

/// The heart of Anthos: "−" and "+" change how often the track comes in the random playback.
/// Each press multiplies or divides its chances by 1.25, as many times as the user wants, within
/// bounds that keep every track playable without any of them taking all the chances.
///
/// Each change shows: the button pressed lights up, and the frequency swells in its color.
class FrequencyPanel extends ConsumerWidget {
  const FrequencyPanel({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frequency = ref.watch(trackFrequencyProvider(track.fingerprint));
    if (frequency == null) return const SizedBox.shrink();

    final trackActions = ref.read(trackActionsProvider);

    return ChangePulse(
      key: ValueKey(track.fingerprint),
      value: frequency.level,
      builder: (_, pulse) => Row(
        children: [
          FrequencyButton(
            icon: Icons.remove_rounded,
            color: AnthosColors.frequencyDown,
            lightStrength: pulse.decreaseStrength,
            tooltip: 'Moins souvent',
            onPressed: frequency.isMinimum
                ? null
                : () => trackActions.changeFrequency(track, -1),
          ),
          Expanded(
            child: _FrequencyDescription(frequency: frequency, pulse: pulse),
          ),
          FrequencyButton(
            icon: Icons.add_rounded,
            color: AnthosColors.frequencyUp,
            lightStrength: pulse.increaseStrength,
            tooltip: 'Plus souvent',
            onPressed: frequency.isMaximum
                ? null
                : () => trackActions.changeFrequency(track, 1),
          ),
        ],
      ),
    );
  }
}

class _FrequencyDescription extends StatelessWidget {
  const _FrequencyDescription({required this.frequency, required this.pulse});

  final TrackFrequency frequency;
  final PulseState pulse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLevel(theme),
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

  Widget _buildLevel(ThemeData theme) {
    final changeColor = pulse.increaseStrength > 0
        ? AnthosColors.frequencyUp
        : AnthosColors.frequencyDown;

    return Transform.scale(
      scale: 1 + _pulseGrowth * pulse.strength,
      child: Text(
        'Fréquence ${formatWeightLevel(frequency.level)}',
        style: theme.textTheme.titleMedium?.copyWith(
          color: Color.lerp(
            theme.colorScheme.onSurface,
            changeColor,
            pulse.strength,
          ),
        ),
      ),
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
