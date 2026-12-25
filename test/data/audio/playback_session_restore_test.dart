import 'dart:async';

import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/library/playable_library_reader.dart';
import 'package:anthos_app/data/repositories/library/track_repository.dart';
import 'package:anthos_app/data/services/audio/playback_controller.dart';
import 'package:anthos_app/data/services/audio/playback_engine.dart';
import 'package:anthos_app/data/services/audio/playback_session_storage.dart';
import 'package:anthos_app/data/services/audio/track_audio_sources.dart';
import 'package:anthos_app/data/services/sync/stream_token_service.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/playback/playback_queue.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_library_storage.dart';
import '../../helpers/test_library.dart';

void main() {
  test('takes back the track and the position of the last launch, though the engine reports a pause '
      'before the library is read', () async {
    final sessionStorage = await _buildSessionStorage(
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

    final engine = _FakePlaybackEngine();
    final controller = PlaybackController(
      engine: engine,
      queue: PlaybackQueue(),
      libraryStore: store,
      libraryReader: PlayableLibraryReader(store: store, canStream: false),
      audioSources: _FakeTrackAudioSources(),
      streamTokenService: _FakeStreamTokenService(),
      trackRepository: TrackRepository(store: store),
      sessionStorage: sessionStorage,
    );

    /* The engine reports its pause as soon as it is listened to, while the library is still
         being read: this is what started a new random playback at each launch */
    await _letPendingWorkRun();
    storedLibrary.complete(_buildStoredLibrary(['a', 'b', 'c']));
    await controller.ready;
    await _letPendingWorkRun();

    expect(controller.queueSnapshot.currentFingerprint, 'b');
    expect(engine.currentFingerprint, 'b');
    expect(engine.loadedPosition, const Duration(seconds: 74));
    expect(sessionStorage.read()?.queue.currentFingerprint, 'b');

    await controller.dispose();
  });

  test('starts a track of the server from its beginning, though its first loading failed while '
      'another track was playing', () async {
    final store = LibraryStore(
      storage: FakeLibraryStorage(
        Future.value(_buildStoredLibrary(['a'], serverFingerprints: ['b'])),
      ),
    );
    await store.load();
    final audioSources = _FakeTrackAudioSources();
    final engine = _FakePlaybackEngine();
    final controller = PlaybackController(
      engine: engine,
      queue: PlaybackQueue(),
      libraryStore: store,
      libraryReader: PlayableLibraryReader(store: store, canStream: true),
      audioSources: audioSources,
      streamTokenService: _FakeStreamTokenService(),
      trackRepository: TrackRepository(store: store),
      sessionStorage: await _buildSessionStorage(
        const PlaybackSession(queue: QueueSnapshot(), position: Duration.zero),
      ),
    );

    const library = PlaybackSource.library();
    await controller.playSource(library, firstFingerprint: 'a');
    await _letPendingWorkRun();
    engine.loadedPosition = const Duration(seconds: 150);

    audioSources.failingOnceFingerprint = 'b';
    await controller.playSource(library, firstFingerprint: 'b');

    expect(engine.currentFingerprint, 'b');
    expect(engine.loadedPosition, Duration.zero);

    await controller.dispose();
  });
}

Future<PlaybackSessionStorage> _buildSessionStorage(
  PlaybackSession session,
) async {
  SharedPreferences.setMockInitialValues({});
  final sessionStorage = PlaybackSessionStorage(
    preferences: await SharedPreferences.getInstance(),
  );
  await sessionStorage.write(session);
  return sessionStorage;
}

/// Lets the microtasks and the timers without delay run, as the event loop of the application does.
Future<void> _letPendingWorkRun() async {
  for (var turn = 0; turn < 5; turn++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// A library with the files of [fingerprints], and [serverFingerprints] only on the server.
StoredLibrary _buildStoredLibrary(
  List<String> fingerprints, {
  List<String> serverFingerprints = const [],
}) {
  return StoredLibrary(
    tracks: [
      for (final fingerprint in fingerprints)
        buildTestTrack(fingerprint, localPath: null),
      for (final fingerprint in serverFingerprints)
        buildTestTrack(fingerprint, localPath: null, isUploaded: true),
    ],
    localFiles: [
      for (final fingerprint in fingerprints)
        LocalFileRecord(
          path: '/music/$fingerprint.mp3',
          fingerprint: fingerprint,
          size: 1000,
          modifiedAtMilliseconds: 0,
          isDownloaded: false,
        ),
    ],
    playlists: const [],
    playlistEntries: const [],
    syncCursor: 0,
  );
}

/// An engine without players: it keeps what it is asked to load, and reports a pause as soon as it
/// is listened to, as the players of just_audio do.
class _FakePlaybackEngine implements PlaybackEngine {
  @override
  Duration crossfadeDuration = Duration.zero;

  @override
  void Function()? onTrackCompleted;

  @override
  void Function()? onCrossfadeStarted;

  @override
  void Function(String fingerprint, PlayerException error)? onError;

  @override
  String? currentFingerprint;

  Duration? loadedPosition;

  @override
  String? get preparedFingerprint => null;

  @override
  bool get isPlaying => false;

  @override
  Duration get position => loadedPosition ?? Duration.zero;

  @override
  Stream<bool> get playingChanges => Stream.value(false);

  @override
  Future<void> load(
    String fingerprint,
    AudioSource source, {
    Duration position = Duration.zero,
  }) async {
    currentFingerprint = fingerprint;
    loadedPosition = position;
  }

  @override
  Future<void> prepareNext(String fingerprint, AudioSource source) async {}

  @override
  Future<void> clearPreparedNext() async {}

  @override
  void play() {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

class _FakeTrackAudioSources implements TrackAudioSources {
  /// The track whose first source cannot be built, as when the network is lost for a moment.
  String? failingOnceFingerprint;

  @override
  Future<AudioSource> build(Track track) async {
    if (track.fingerprint == failingOnceFingerprint) {
      failingOnceFingerprint = null;
      throw StateError('No access to the server');
    }

    return AudioSource.uri(Uri.file(track.localPath ?? track.fingerprint));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

/// Only told to forget its token: the fake sources never ask it for an address.
class _FakeStreamTokenService implements StreamTokenService {
  @override
  void forget() {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}
