import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:flutter/material.dart';

/* The light above which a dark sign is easier to see on the button than a colored one */
const double _darkSignStrength = 0.4;

/// The "−" or the "+" that changes a frequency, in its [color].
class FrequencyButton extends StatelessWidget {
  const FrequencyButton({
    super.key,
    required this.icon,
    required this.color,
    this.lightStrength = 0,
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
