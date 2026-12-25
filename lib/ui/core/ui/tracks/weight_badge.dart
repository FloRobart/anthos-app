import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/utils/frequency_text.dart';
import 'package:flutter/material.dart';

/// The frequency of a track in the lists, when the user changed it: "+3" in magenta, "−2" in cyan.
class WeightBadge extends StatelessWidget {
  const WeightBadge({super.key, required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    if (level == 0) return const SizedBox.shrink();

    final color = level > 0
        ? AnthosColors.frequencyUp
        : AnthosColors.frequencyDown;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        formatWeightLevel(level),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
