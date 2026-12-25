import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/domain/shuffle/capped_probabilities.dart';

/// The chance [track] has of being drawn among the tracks of [pool], between 0 and 1, before the
/// last tracks played are set aside. Null when the track is not in the pool.
double? computeTrackProbability(
  Track track,
  List<Track> pool, {
  double maximumProbability = Constantes.maximumTrackProbability,
}) {
  final trackIndex = pool.indexWhere(
    (poolTrack) => poolTrack.fingerprint == track.fingerprint,
  );
  if (trackIndex < 0) return null;

  /* The level of the track given, which may have changed since the pool was built */
  final weights = [
    for (final poolTrack in pool) WeightLevel.weightOf(poolTrack.weightLevel),
  ];
  weights[trackIndex] = WeightLevel.weightOf(track.weightLevel);

  return computeCappedProbabilities(weights, maximumProbability)[trackIndex];
}
