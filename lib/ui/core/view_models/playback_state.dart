import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/playback/sleep_timer_state.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/view_models/followed_value.dart';

/// The track being played, null when there is none.
final currentTrackProvider = followedValueProvider<Track?>(
  current: (ref) => ref.watch(playbackControllerProvider).currentTrack,
  changes: (ref) => ref.watch(playbackControllerProvider).currentTracks,
);

final queueSnapshotProvider = followedValueProvider<QueueSnapshot>(
  current: (ref) => ref.watch(playbackControllerProvider).queueSnapshot,
  changes: (ref) => ref.watch(playbackControllerProvider).queueSnapshots,
);

final isPlayingProvider = followedValueProvider<bool>(
  current: (ref) => ref.watch(playbackControllerProvider).engine.isPlaying,
  changes: (ref) => ref.watch(playbackControllerProvider).engine.playingChanges,
);

final sleepTimerStateProvider = followedValueProvider<SleepTimerState>(
  current: (ref) => ref.watch(playbackControllerProvider).sleepTimer.state,
  changes: (ref) => ref.watch(playbackControllerProvider).sleepTimer.states,
);
