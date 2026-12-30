import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/services/audio/playback_controller.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

import '../../helpers/fake_library_storage.dart';
import '../../helpers/fake_playback.dart';

/* Longer than the time during which the changes of the library are grouped */
const Duration _untilLibraryChanged = Duration(milliseconds: 800);

/// The track whose file is only on the server.
const String _serverTrack = 'c';

void main() {
  late FakePlaybackEngine engine;
  late PlaybackController controller;

  setUp(() async {
    final store = LibraryStore(
      storage: FakeLibraryStorage(
        Future.value(
          buildStoredLibrary(['a', 'b'], serverFingerprints: [_serverTrack]),
        ),
      ),
    );
    await store.load();
    engine = FakePlaybackEngine();
    controller = buildTestPlaybackController(
      store: store,
      engine: engine,
      sessionStorage: await buildSessionStorage(),
      canStream: true,
    );
    await controller.ready;
  });

  tearDown(() => controller.dispose());

  Future<void> playFrom(String fingerprint) {
    return controller.playSource(
      const PlaybackSource.library(),
      firstFingerprint: fingerprint,
      isShuffleEnabled: false,
    );
  }

  Future<void> hideCurrentTrack() async {
    final fingerprint = engine.currentFingerprint!;
    controller.trackRepository.setHidden([fingerprint], isHidden: true);
    await Future<void>.delayed(_untilLibraryChanged);
  }

  group('when the current track is hidden', () {
    test('the next one plays, even after a pause', () async {
      await playFrom('a');
      await controller.pause();
      await controller.play();

      await hideCurrentTrack();

      expect(engine.currentFingerprint, 'b');
      expect(engine.isPlaying, isTrue);
    });

    test('the next one stays paused when the user paused', () async {
      await playFrom('a');
      await controller.pause();

      await hideCurrentTrack();

      expect(engine.currentFingerprint, 'b');
      expect(engine.isPlaying, isFalse);
    });

    test('the next one stays paused when the system paused', () async {
      await playFrom('a');
      /* As when a headset is unplugged: the player pauses by itself */
      engine.isPlaying = false;

      await hideCurrentTrack();

      expect(engine.currentFingerprint, 'b');
      expect(engine.isPlaying, isFalse);
    });
  });

  test('a track lost by the network plays again, even after a pause', () async {
    await playFrom(_serverTrack);
    await controller.pause();
    await controller.play();

    engine.isPlaying = false;
    engine.onError!(_serverTrack, PlayerException(0, 'Network lost', null));
    await letPendingWorkRun();

    expect(engine.currentFingerprint, _serverTrack);
    expect(engine.isPlaying, isTrue);
  });
}
