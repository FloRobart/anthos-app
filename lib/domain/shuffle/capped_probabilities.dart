import 'dart:math';

/* Rounding errors of the floating point numbers, ignored when a share is compared to the cap */
const double _comparisonTolerance = 1e-12;

/// Shares the chances of being played between tracks, in proportion to their weights, but gives
/// none of them more than [maximumProbability]: what a track cannot take is shared between the
/// others, again in proportion to their weights ("water filling").
///
/// The cap never goes below an equal share: with 2 tracks, each one can always reach 50 %.
/// Returns the probability of each weight, in the same order. They add up to 1.
List<double> computeCappedProbabilities(
  List<double> weights,
  double maximumProbability,
) {
  if (weights.isEmpty) return const [];

  final cap = max(maximumProbability, 1 / weights.length);
  final isCapped = List<bool>.filled(weights.length, false);

  var hasNewCappedWeight = true;
  while (hasNewCappedWeight) {
    hasNewCappedWeight = _capOverflowingWeights(weights, isCapped, cap);
  }

  final scale = _computeUncappedScale(weights, isCapped, cap);

  return [
    for (var index = 0; index < weights.length; index++)
      isCapped[index] ? cap : weights[index] * scale,
  ];
}

/// Caps the weights whose share goes over [cap]. Returns whether one was capped: the others then
/// share what it leaves, and may go over the cap in turn.
bool _capOverflowingWeights(
  List<double> weights,
  List<bool> isCapped,
  double cap,
) {
  final scale = _computeUncappedScale(weights, isCapped, cap);
  var hasCappedWeight = false;

  for (var index = 0; index < weights.length; index++) {
    final isUnderCap = weights[index] * scale <= cap + _comparisonTolerance;
    if (isCapped[index] || isUnderCap) continue;

    isCapped[index] = true;
    hasCappedWeight = true;
  }

  return hasCappedWeight;
}

/// The factor that turns the weights not capped into probabilities: they share what the capped
/// ones leave, in proportion to their weights.
double _computeUncappedScale(
  List<double> weights,
  List<bool> isCapped,
  double cap,
) {
  var uncappedWeight = 0.0;
  var cappedCount = 0;

  for (var index = 0; index < weights.length; index++) {
    if (isCapped[index]) cappedCount++;
    if (!isCapped[index]) uncappedWeight += weights[index];
  }

  if (uncappedWeight <= 0) return 0;

  return max(0.0, 1 - cappedCount * cap) / uncappedWeight;
}
