import 'package:anthos_app/domain/models/tracks/weight_level.dart';

/* French typography: a narrow no-break space before "%", and the true minus sign */
const String _narrowNoBreakSpace = ' ';
const String _minusSign = '−';

/// The level of frequency of a track, signed: "+3", "−2", "0".
String formatWeightLevel(int level) {
  if (level > 0) return '+$level';
  if (level < 0) return '$_minusSign${-level}';

  return '0';
}

/// How much more often the track comes than a track left at 0: "×1,95".
String formatWeightMultiplier(int level) {
  final multiplier = WeightLevel.weightOf(level);
  final decimals = multiplier >= 10 ? 0 : 2;

  return '×${_formatDecimal(multiplier, decimals)}';
}

/// A probability between 0 and 1, in percent: "4,2 %", "< 0,1 %", "12 %".
String formatProbability(double probability) {
  final percent = probability * 100;
  if (percent < 0.1) return '<${_narrowNoBreakSpace}0,1$_narrowNoBreakSpace%';

  final decimals = percent >= 10 ? 0 : 1;
  return '${_formatDecimal(percent, decimals)}$_narrowNoBreakSpace%';
}

/// The frequency of a track in one line: "Fréquence +3 · 4,2 %".
String describeFrequency(int level, double? probability) {
  final levelText = 'Fréquence ${formatWeightLevel(level)}';
  if (probability == null) return levelText;

  return '$levelText · ${formatProbability(probability)}';
}

/// The frequency a press on "−" or "+" has just given, which says when a bound is reached:
/// "Fréquence +4 · 5,1 %", "Fréquence +20 · maximum".
String describeNewFrequency(int level, double? probability) {
  final levelText = 'Fréquence ${formatWeightLevel(level)}';
  if (WeightLevel.isMaximum(level)) return '$levelText · maximum';
  if (WeightLevel.isMinimum(level)) return '$levelText · minimum';

  return describeFrequency(level, probability);
}

String _formatDecimal(double value, int decimals) {
  return value.toStringAsFixed(decimals).replaceAll('.', ',');
}
