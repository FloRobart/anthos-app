import 'dart:math';

/// The frequency of a track in the random playback: a level, each "+" multiplying its chance of
/// being played by 1.25, each "−" dividing it. The bounds are the ones of the API and of the
/// database: no track can reach 0 % (it would never play again) nor take every chance.
abstract final class WeightLevel {
  static const int minimum = -10;
  static const int maximum = 20;
  static const int neutral = 0;
  static const double stepMultiplier = 1.25;

  /// The level kept inside its bounds.
  static int clamp(int level) => level.clamp(minimum, maximum);

  /// The weight of a track in the random draw: 1 at the neutral level.
  static double weightOf(int level) =>
      pow(stepMultiplier, clamp(level)).toDouble();

  static bool isMinimum(int level) => level <= minimum;

  static bool isMaximum(int level) => level >= maximum;
}
