import 'dart:typed_data';

import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/data/services/audio/playback_controller.dart';
import 'package:anthos_app/data/services/audio/playback_engine.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/playback/sleep_timer_state.dart';
import 'package:anthos_app/domain/models/settings/app_settings.dart';
import 'package:anthos_app/domain/models/sync/transfer_status.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/playback/playback_queue.dart';
import 'package:anthos_app/ui/core/themes/app_theme.dart';
import 'package:anthos_app/ui/core/view_models/followed_value.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:anthos_app/ui/library/view_models/library_permission_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shows [screen] on a display of [size], with [library] in memory and [currentTrack] playing.
/// The library changes with [libraryChanges], when the test needs it, and the changes the user
/// makes to it go to [store].
Future<void> pumpTestScreen(
  WidgetTester tester,
  Widget screen, {
  required Size size,
  required PlayableLibrary library,
  required Track currentTrack,
  Stream<PlayableLibrary> libraryChanges = const Stream.empty(),
  LibraryStore? store,
  FakePlaybackController? controller,
  TransferStatus transferStatus = const TransferStatus(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (store != null) libraryStoreProvider.overrideWithValue(store),
        playableLibraryProvider.overrideWith(
          () => _follow(library, libraryChanges),
        ),
        appSettingsProvider.overrideWith(() => _follow(const AppSettings())),
        scanProgressProvider.overrideWith(() => _follow(null)),
        transferStatusProvider.overrideWith(() => _follow(transferStatus)),
        currentTrackProvider.overrideWith(() => _follow(currentTrack)),
        isPlayingProvider.overrideWith(() => _follow(true)),
        sleepTimerStateProvider.overrideWith(
          () => _follow(const SleepTimerState.off()),
        ),
        queueSnapshotProvider.overrideWith(
          () => _follow(
            QueueSnapshot(
              currentFingerprint: currentTrack.fingerprint,
              upNextFingerprints: const ['track5', 'unknown', 'track6'],
              nextSourceFingerprint: 'track9',
            ),
          ),
        ),
        isAudioPermissionMissingProvider.overrideWith((ref) async => true),
        coverRepositoryProvider.overrideWithValue(_FakeCoverRepository()),
        playbackControllerProvider.overrideWithValue(
          controller ?? FakePlaybackController(),
        ),
      ],
      child: MaterialApp(theme: AppTheme.build(), home: screen),
    ),
  );
  await tester.pump();
}

/// A value that starts at [value], then follows [changes].
FollowedValueNotifier<T> _follow<T>(
  T value, [
  Stream<T> changes = const Stream.empty(),
]) {
  return FollowedValueNotifier<T>(
    readCurrent: (_) => value,
    readChanges: (_) => changes,
  );
}

/// Every cover is known to be missing: the screens show their placeholder without loading.
class _FakeCoverRepository implements CoverRepository {
  @override
  Uint8List? readCachedCover(Track track, CoverSize size) => Uint8List(0);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

class _FakePlaybackEngine implements PlaybackEngine {
  @override
  Stream<Duration> get positionChanges => const Stream.empty();

  @override
  Duration? get duration => const Duration(minutes: 3);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

/// The commands the screens hand to their buttons, which do nothing here.
class FakePlaybackController implements PlaybackController {
  /// Called with the level change of each press on "−" and "+".
  void Function(int levelChange)? onFrequencyChanged;

  /// The tracks of each change made to several of them at once, with its level change.
  final List<(List<String> fingerprints, int levelChange)> groupedChanges = [];

  int skipToPreviousCount = 0;

  @override
  final PlaybackEngine engine = _FakePlaybackEngine();

  @override
  final PlaybackQueue queue = PlaybackQueue();

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> skipToNext() async {}

  @override
  Future<void> skipToPrevious() async => skipToPreviousCount++;

  @override
  Track? changeFrequency(String fingerprint, int levelChange) {
    onFrequencyChanged?.call(levelChange);
    return null;
  }

  @override
  List<Track> changeFrequencies(List<String> fingerprints, int levelChange) {
    groupedChanges.add((fingerprints, levelChange));
    return const [];
  }

  @override
  void setShuffleEnabled(bool isShuffleEnabled) {}

  @override
  void setRepeatMode(PlaybackRepeatMode repeatMode) {}

  @override
  void clearUpNext() {}

  @override
  void moveInUpNext(int oldIndex, int newIndex) {}

  @override
  void removeFromUpNext(int index) {}

  @override
  Future<void> jumpToUpNext(int index) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}
