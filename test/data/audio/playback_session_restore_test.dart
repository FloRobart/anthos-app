import 'dart:async';

import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/services/audio/playback_session_storage.dart';
import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_library_storage.dart';
import '../../helpers/fake_playback.dart';

void main() {
  test(
    'keeps the whole queue and the position from one launch to the next',
    () async {
      const session = PlaybackSession(
        queue: QueueSnapshot(
          source: PlaybackSource.playlist('playlist'),
          isShuffleEnabled: false,
          repeatMode: PlaybackRepeatMode.all,
          currentFingerprint: 'c',
          upNextFingerprints: ['d', 'e'],
          rewoundFingerprints: ['d'],
          nextSourceFingerprint: 'f',
          lastSourceFingerprint: 'c',
          historyFingerprints: ['a', 'b'],
        ),
        position: Duration(seconds: 74),
      );

      final sessionStorage = await buildSessionStorage(session);
      final readSession = sessionStorage.read();

      expect(readSession?.queue, session.queue);
      expect(readSession?.position, session.position);
    },
  );

  test('takes back the track and the position of the last launch, though the engine reports a pause '
      'before the library is read', () async {
    final sessionStorage = await buildSessionStorage(
      const PlaybackSession(
        queue: QueueSnapshot(
          currentFingerprint: 'b',
          lastSourceFingerprint: 'b',
        ),
        position: Duration(seconds: 74),
      ),
    );
    final storedLibrary = Completer<StoredLibrary>();
    final store = LibraryStore(
      storage: FakeLibraryStorage(storedLibrary.future),
    );
    unawaited(store.load());

    final engine = FakePlaybackEngine();
    final controller = buildTestPlaybackController(
      store: store,
      engine: engine,
      sessionStorage: sessionStorage,
    );

    /* The engine reports its pause as soon as it is listened to, while the library is still
         being read: this is what started a new random playback at each launch */
    await letPendingWorkRun();
    storedLibrary.complete(buildStoredLibrary(['a', 'b', 'c']));
    await controller.ready;
    await letPendingWorkRun();

    expect(controller.queueSnapshot.currentFingerprint, 'b');
    expect(engine.currentFingerprint, 'b');
    expect(engine.position, const Duration(seconds: 74));
    expect(sessionStorage.read()?.queue.currentFingerprint, 'b');

    await controller.dispose();
  });

  test('starts a track of the server from its beginning, though its first loading failed while '
      'another track was playing', () async {
    final store = LibraryStore(
      storage: FakeLibraryStorage(
        Future.value(buildStoredLibrary(['a'], serverFingerprints: ['b'])),
      ),
    );
    await store.load();
    final audioSources = FakeTrackAudioSources();
    final engine = FakePlaybackEngine();
    final controller = buildTestPlaybackController(
      store: store,
      engine: engine,
      sessionStorage: await buildSessionStorage(),
      audioSources: audioSources,
      canStream: true,
    );

    const library = PlaybackSource.library();
    await controller.playSource(library, firstFingerprint: 'a');
    await letPendingWorkRun();
    engine.position = const Duration(seconds: 150);

    audioSources.failingOnceFingerprint = 'b';
    await controller.playSource(library, firstFingerprint: 'b');

    expect(engine.currentFingerprint, 'b');
    expect(engine.position, Duration.zero);

    await controller.dispose();
  });
}
