import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/services/audio/playback_controller.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_library_storage.dart';
import '../../helpers/fake_playback.dart';

/* A position from which "previous" starts the track again */
const Duration _wellIntoTheTrack = Duration(seconds: 80);

void main() {
  late FakePlaybackEngine engine;
  late PlaybackController controller;

  setUp(() async {
    final store = LibraryStore(
      storage: FakeLibraryStorage(
        Future.value(buildStoredLibrary(['a', 'b', 'c'])),
      ),
    );
    await store.load();
    engine = FakePlaybackEngine();
    controller = buildTestPlaybackController(
      store: store,
      engine: engine,
      sessionStorage: await buildSessionStorage(),
    );
    await controller.ready;
  });

  tearDown(() => controller.dispose());

  Future<void> playFirstTrackInOrder() {
    return controller.playSource(
      const PlaybackSource.library(),
      isShuffleEnabled: false,
    );
  }

  test(
    'goes back to the track played before, from the start of a track',
    () async {
      await playFirstTrackInOrder();
      await controller.skipToNext();
      expect(controller.hasPrevious, isTrue);

      await controller.skipToPrevious();

      expect(engine.currentFingerprint, 'a');
      expect(engine.isPlaying, isTrue);
      expect(controller.hasPrevious, isFalse);
    },
  );

  test('starts a track again when it has been playing for a while', () async {
    await playFirstTrackInOrder();
    await controller.skipToNext();
    engine.position = _wellIntoTheTrack;

    await controller.skipToPrevious();
    expect(engine.currentFingerprint, 'b');
    expect(engine.position, Duration.zero);

    await controller.skipToPrevious();
    expect(engine.currentFingerprint, 'a');
  });

  test('plays the track started again, even if it was paused', () async {
    await playFirstTrackInOrder();
    engine.position = _wellIntoTheTrack;
    await controller.pause();

    await controller.skipToPrevious();

    expect(engine.currentFingerprint, 'a');
    expect(engine.position, Duration.zero);
    expect(engine.isPlaying, isTrue);
  });

  test('does nothing when nothing was ever played', () async {
    await controller.skipToPrevious();

    expect(controller.queueSnapshot.currentFingerprint, isNull);
    expect(engine.isPlaying, isFalse);
  });
}
