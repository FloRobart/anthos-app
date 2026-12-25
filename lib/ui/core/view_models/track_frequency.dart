import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/domain/shuffle/track_probability.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The frequency of a track as the screens show it.
class TrackFrequency {
  const TrackFrequency({
    required this.track,
    required this.probability,
    required this.isInCurrentSource,
  });

  final Track track;

  /// The chance of the track of being drawn, between 0 and 1.
  final double? probability;

  /// Whether the probability is the one of the current playback, or else of the whole library.
  final bool isInCurrentSource;

  int get level => track.weightLevel;

  bool get isMinimum => WeightLevel.isMinimum(level);

  bool get isMaximum => WeightLevel.isMaximum(level);
}

/// The frequency of the track [fingerprint], computed again at each change of the library or of
/// the source of the playback. Null when the track is not in the library.
final trackFrequencyProvider = Provider.autoDispose
    .family<TrackFrequency?, String>((ref, fingerprint) {
      final library = ref.watch(playableLibraryProvider);
      ref.watch(queueSnapshotProvider.select((queue) => queue.source));

      final track = library.track(fingerprint);
      if (track == null) return null;

      final sourceTracks = ref
          .read(playbackControllerProvider)
          .queue
          .sourceTracks(library);
      final probabilityInSource = computeTrackProbability(track, sourceTracks);

      return TrackFrequency(
        track: track,
        probability:
            probabilityInSource ??
            computeTrackProbability(track, library.tracks),
        isInCurrentSource: probabilityInSource != null,
      );
    });
