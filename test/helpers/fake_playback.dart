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
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/playback/playback_queue.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_library.dart';

/// The playback of the application on the library of [store], with an [engine] that plays nothing.
PlaybackController buildTestPlaybackController({
  required LibraryStore store,
  required PlaybackEngine engine,
  required PlaybackSessionStorage sessionStorage,
  TrackAudioSources? audioSources,
  bool canStream = false,
}) {
  return PlaybackController(
    engine: engine,
    queue: PlaybackQueue(),
    libraryStore: store,
    libraryReader: PlayableLibraryReader(store: store, canStream: canStream),
    audioSources: audioSources ?? FakeTrackAudioSources(),
    streamTokenService: FakeStreamTokenService(),
    trackRepository: TrackRepository(store: store),
    sessionStorage: sessionStorage,
  );
}

/// The storage of the last playback, holding [session].
Future<PlaybackSessionStorage> buildSessionStorage([
  PlaybackSession session = const PlaybackSession(
    queue: QueueSnapshot(),
    position: Duration.zero,
  ),
]) async {
  SharedPreferences.setMockInitialValues({});
  final sessionStorage = PlaybackSessionStorage(
    preferences: await SharedPreferences.getInstance(),
  );
  await sessionStorage.write(session);
  return sessionStorage;
}

/// Lets the microtasks and the timers without delay run, as the event loop of the application does.
Future<void> letPendingWorkRun() async {
  for (var turn = 0; turn < 5; turn++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// A library with the files of [fingerprints], and [serverFingerprints] only on the server.
StoredLibrary buildStoredLibrary(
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
class FakePlaybackEngine implements PlaybackEngine {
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

  /// The position in the track loaded. The tests move it, since nothing plays.
  @override
  Duration position = Duration.zero;

  @override
  bool isPlaying = false;

  @override
  String? get preparedFingerprint => null;

  @override
  Duration get bufferedPosition => Duration.zero;

  @override
  ProcessingState get processingState => ProcessingState.ready;

  @override
  Stream<bool> get playingChanges => Stream.value(false);

  @override
  Stream<PlaybackEvent> get playbackEvents => const Stream.empty();

  @override
  Future<void> load(
    String fingerprint,
    AudioSource source, {
    Duration position = Duration.zero,
  }) async {
    currentFingerprint = fingerprint;
    this.position = position;
  }

  @override
  Future<void> prepareNext(String fingerprint, AudioSource source) async {}

  @override
  Future<void> clearPreparedNext() async {}

  @override
  void play() => isPlaying = true;

  @override
  Future<void> pause() async => isPlaying = false;

  @override
  Future<void> seek(Duration position) async => this.position = position;

  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

class FakeTrackAudioSources implements TrackAudioSources {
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
class FakeStreamTokenService implements StreamTokenService {
  @override
  void forget() {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}
