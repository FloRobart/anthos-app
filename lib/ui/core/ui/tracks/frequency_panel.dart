import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/ui/widgets/change_pulse.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:anthos_app/ui/core/view_models/track_frequency.dart';
import 'package:anthos_app/utils/frequency_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/* How much bigger the frequency gets when it has just changed */
const double _pulseGrowth = 0.35;

/* The light above which a dark sign is easier to see on the button than a colored one */
const double _darkSignStrength = 0.4;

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
          _FrequencyButton(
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
          _FrequencyButton(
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

class _FrequencyButton extends StatelessWidget {
  const _FrequencyButton({
    required this.icon,
    required this.color,
    required this.lightStrength,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;

  /// From 1 when the button has just changed the frequency, to 0 at rest.
  final double lightStrength;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final restingBackground = color.withValues(alpha: 0.18);
    final signColor = lightStrength > _darkSignStrength
        ? AnthosColors.midnight
        : color;

    return IconButton.filledTonal(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: 28,
      style: IconButton.styleFrom(
        backgroundColor: Color.lerp(restingBackground, color, lightStrength),
        highlightColor: color.withValues(alpha: 0.5),
        minimumSize: const Size.square(52),
      ),
      /* The color is on the icon: the one of a button changes with a delay, and the sign would be
         hard to see on the lit button */
      icon: Icon(icon, color: onPressed == null ? null : signColor),
    );
  }
}
