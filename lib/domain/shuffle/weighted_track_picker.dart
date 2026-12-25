import 'dart:math';

import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/domain/shuffle/capped_probabilities.dart';

/// Draws the next track of the random playback: each track has a chance in proportion to its
/// weight (its frequency), capped so that none takes every chance, and the last tracks played
/// cannot come again right away.
class WeightedTrackPicker {
  const WeightedTrackPicker({
    this.maximumProbability = Constantes.maximumTrackProbability,
  });

  final double maximumProbability;

  /// Number of the last tracks played that cannot come again right away: half of the other
  /// tracks, between 1 and 3. Never all of them, so that there is always a track to play.
  static int recentExclusionCount(int poolSize) {
    if (poolSize <= 1) return 0;

    final halfOfOthers = (poolSize - 1) ~/ 2;
    return min(halfOfOthers.clamp(1, 3), poolSize - 1);
  }

  /// Draws a track of [pool]. [recentFingerprints] are the tracks played, the latest last, the
  /// current one included. Returns null when the pool is empty.
  Track? pickNext({
    required List<Track> pool,
    required List<String> recentFingerprints,
    required Random random,
  }) {
    final candidates = _removeRecentTracks(pool, recentFingerprints);
    if (candidates.isEmpty) return null;

    final probabilities = computeCappedProbabilities([
      for (final track in candidates) WeightLevel.weightOf(track.weightLevel),
    ], maximumProbability);

    return candidates[_drawIndex(probabilities, random.nextDouble())];
  }

  /// The tracks of the pool, without the last ones played.
  List<Track> _removeRecentTracks(
    List<Track> pool,
    List<String> recentFingerprints,
  ) {
    final excludedFingerprints = _findExcludedFingerprints(
      pool,
      recentFingerprints,
    );
    if (excludedFingerprints.isEmpty) return pool;

    return [
      for (final track in pool)
        if (!excludedFingerprints.contains(track.fingerprint)) track,
    ];
  }

  /// The last tracks played that belong to the pool, as many as [recentExclusionCount] allows.
  Set<String> _findExcludedFingerprints(
    List<Track> pool,
    List<String> recentFingerprints,
  ) {
    final exclusionCount = recentExclusionCount(pool.length);
    final poolFingerprints = {for (final track in pool) track.fingerprint};
    final excludedFingerprints = <String>{};

    for (final fingerprint in recentFingerprints.reversed) {
      if (excludedFingerprints.length >= exclusionCount) break;
      if (poolFingerprints.contains(fingerprint)) {
        excludedFingerprints.add(fingerprint);
      }
    }

    return excludedFingerprints;
  }

  /// The index whose cumulated probability first goes over [randomValue], between 0 and 1.
  int _drawIndex(List<double> probabilities, double randomValue) {
    var cumulatedProbability = 0.0;

    for (var index = 0; index < probabilities.length; index++) {
      cumulatedProbability += probabilities[index];
      if (randomValue < cumulatedProbability) return index;
    }

    /* Rounding errors may leave the sum a little below 1 */
    return probabilities.length - 1;
  }
}
