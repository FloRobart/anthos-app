import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/playback/sleep_timer_state.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/view_models/followed_value.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The track being played, null when there is none.
final currentTrackProvider = followedValueProvider<Track?>(
  current: (ref) => ref.watch(playbackControllerProvider).currentTrack,
  changes: (ref) => ref.watch(playbackControllerProvider).currentTracks,
);

final queueSnapshotProvider = followedValueProvider<QueueSnapshot>(
  current: (ref) => ref.watch(playbackControllerProvider).queueSnapshot,
  changes: (ref) => ref.watch(playbackControllerProvider).queueSnapshots,
);

/// Whether a track was played before the current one: the button "previous" goes back to it.
final hasPreviousTrackProvider = Provider<bool>((ref) {
  final library = ref.watch(playableLibraryProvider);
  ref.watch(queueSnapshotProvider.select((queue) => queue.historyFingerprints));

  return ref.read(playbackControllerProvider).queue.hasPrevious(library);
});

final isPlayingProvider = followedValueProvider<bool>(
  current: (ref) => ref.watch(playbackControllerProvider).engine.isPlaying,
  changes: (ref) => ref.watch(playbackControllerProvider).engine.playingChanges,
);

final sleepTimerStateProvider = followedValueProvider<SleepTimerState>(
  current: (ref) => ref.watch(playbackControllerProvider).sleepTimer.state,
  changes: (ref) => ref.watch(playbackControllerProvider).sleepTimer.states,
);
