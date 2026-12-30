import 'package:anthos_app/data/repositories/library/library_editor.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/utils/clock.dart';

/// The changes the user makes to the tracks: their frequency, their plays, and whether they are hidden.
class TrackRepository {
  const TrackRepository({required this.store});

  final LibraryStore store;

  /// Changes the frequency of tracks by [levelChange] levels, within the bounds. Returns the
  /// tracks the library knows, unchanged for the ones at a bound.
  List<Track> changeWeights(List<String> fingerprints, int levelChange) {
    return store.edit((editor) {
      final changedTracks = <Track>[];

      for (final fingerprint in fingerprints) {
        final track = editor.track(fingerprint);
        if (track == null) continue;

        changedTracks.add(_changeWeight(editor, track, levelChange));
      }

      return changedTracks;
    });
  }

  Track _changeWeight(LibraryEditor editor, Track track, int levelChange) {
    final newLevel = WeightLevel.clamp(track.weightLevel + levelChange);
    if (newLevel == track.weightLevel) return track;

    final changedTrack = track.copyWith(
      weightLevel: newLevel,
      weightChangedAt: currentTime(),
      localRevision: track.localRevision + 1,
    );
    editor.putTrack(changedTrack);
    return changedTrack;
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

  /// Hides tracks from the library and from the random playback, on every device, or shows them
  /// again. Hiding them deletes their copy on the server; their files stay on the devices.
  void setHidden(List<String> fingerprints, {required bool isHidden}) {
    store.edit((editor) {
      for (final fingerprint in fingerprints) {
        final track = editor.track(fingerprint);
        if (track == null || track.isDeleted == isHidden) continue;

        editor.putTrack(
          track.copyWith(
            isDeleted: isHidden,
            deletionChangedAt: currentTime(),
            localRevision: track.localRevision + 1,
          ),
        );
      }
    });
  }
}
