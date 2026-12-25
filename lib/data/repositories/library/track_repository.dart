import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/utils/clock.dart';

/// The changes the user makes to the tracks: their frequency, their plays, and whether they are hidden.
class TrackRepository {
  const TrackRepository({required this.store});

  final LibraryStore store;

  /// Changes the frequency of a track by [levelChange] levels, within the bounds. Returns the
  /// track, unchanged at a bound, or null when the library does not know it.
  Track? changeWeight(String fingerprint, int levelChange) {
    return store.edit((editor) {
      final track = editor.track(fingerprint);
      if (track == null) return null;

      final newLevel = WeightLevel.clamp(track.weightLevel + levelChange);
      if (newLevel == track.weightLevel) return track;

      final changedTrack = track.copyWith(
        weightLevel: newLevel,
        weightChangedAt: currentTime(),
        localRevision: track.localRevision + 1,
      );
      editor.putTrack(changedTrack);
      return changedTrack;
    });
  }

  /// Counts one more play of a track.
  void recordPlay(String fingerprint) {
    store.edit((editor) {
      final track = editor.track(fingerprint);
      if (track == null) return;

      editor.putTrack(
        track.copyWith(
          pendingPlayCount: track.pendingPlayCount + 1,
          lastPlayedAt: currentTime(),
          localRevision: track.localRevision + 1,
        ),
      );
    });
  }

  /// Hides a track from the library and from the random playback, on every device, or shows it
  /// again. Hiding it deletes its copy on the server; its file stays on the devices.
  void setHidden(String fingerprint, {required bool isHidden}) {
    store.edit((editor) {
      final track = editor.track(fingerprint);
      if (track == null || track.isDeleted == isHidden) return;

      editor.putTrack(
        track.copyWith(
          isDeleted: isHidden,
          deletionChangedAt: currentTime(),
          localRevision: track.localRevision + 1,
        ),
      );
    });
  }
}
