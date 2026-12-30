import 'dart:async';

import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/library/playable_library_reader.dart';
import 'package:anthos_app/data/repositories/library/track_repository.dart';
import 'package:anthos_app/data/services/audio/play_counter.dart';
import 'package:anthos_app/data/services/audio/playback_engine.dart';
import 'package:anthos_app/data/services/audio/playback_session_storage.dart';
import 'package:anthos_app/data/services/audio/sleep_timer.dart';
import 'package:anthos_app/data/services/audio/track_audio_sources.dart';
import 'package:anthos_app/data/services/sync/stream_token_service.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/settings/app_settings.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/playback/playback_queue.dart';
import 'package:anthos_app/domain/shuffle/track_probability.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

/* Tracks that fail one after the other before the playback gives up: the files are out of reach */
const int _maximumConsecutiveErrors = 5;

/* Changes of the library handled together: a burst of "+" handles the last one only */
const Duration _libraryChangesDelay = Duration(milliseconds: 300);

/* Time between two saves of the position of the playback */
const Duration _sessionSaveInterval = Duration(seconds: 15);

/// Runs the playback: the queue decides the order, the engine plays, and this class goes from one
/// to the other at the end of each track, on each command, and on each change of the library.
class PlaybackController {
  PlaybackController({
    required this.engine,
    required this.queue,
    required this.libraryStore,
    required this.libraryReader,
    required this.audioSources,
    required this.streamTokenService,
    required this.trackRepository,
    required this.sessionStorage,
  }) {
    ready = _initialize();
  }

  final PlaybackEngine engine;
  final PlaybackQueue queue;
  final LibraryStore libraryStore;
  final PlayableLibraryReader libraryReader;
  final TrackAudioSources audioSources;
  final StreamTokenService streamTokenService;
  final TrackRepository trackRepository;
  final PlaybackSessionStorage sessionStorage;

  /// Completes once the library is read and the last playback taken back.
  late final Future<void> ready;

  late final SleepTimer sleepTimer = SleepTimer(onExpired: pause);
  late final PlayCounter _playCounter = PlayCounter(
    onPlayCounted: _onPlayCounted,
  );

  final BehaviorSubject<QueueSnapshot> _queueSnapshots = BehaviorSubject.seeded(
    const QueueSnapshot(),
  );
  final BehaviorSubject<Track?> _currentTracks = BehaviorSubject.seeded(null);
  final StreamController<String> _errors = StreamController.broadcast();
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  /* Each load gets a number: a load overtaken by a newer one stops at its next step */
  int _loadGeneration = 0;

  /// Whether the user wants the playback to go on: a load finished after a pause stays paused.
  bool _shouldPlay = false;

  /// Position to start from at the next load: the one of the last launch, or of a stop.
  Duration? _pendingPosition;

  /// Whether the session of the last launch is read. A save before that, such as the pause the
  /// engine reports as soon as it starts, would replace it with an empty queue.
  bool _isSessionRestored = false;

  int _consecutiveErrorCount = 0;
  String? _retriedFingerprint;
  Timer? _pausedTimeout;
  Timer? _sessionSaveTimer;

  PlayableLibrary get _library => libraryReader.current;

  /// Whether [ready] is complete: before that, the current track is not known yet.
  bool get isReady => _isSessionRestored;

  /// The position in the current track of the queue. While it loads, the engine still holds the
  /// former track, whose position means nothing for this one.
  Duration get _currentTrackPosition {
    final isLoadedInEngine =
        engine.currentFingerprint != null &&
        engine.currentFingerprint == queue.currentFingerprint;

    return isLoadedInEngine
        ? engine.position
        : _pendingPosition ?? Duration.zero;
  }

  QueueSnapshot get queueSnapshot => _queueSnapshots.value;

  Stream<QueueSnapshot> get queueSnapshots => _queueSnapshots.stream;

  Track? get currentTrack => _currentTracks.value;

  /// The current track at each change of the track, or of its tags or frequency.
  Stream<Track?> get currentTracks => _currentTracks.stream;

  /// A message for the user each time the playback gives up.
  Stream<String> get errors => _errors.stream;

  /// The track that follows the current one, chosen in advance. Null when none does.
  Track? get nextTrack {
    final nextFingerprint =
        queueSnapshot.upNextFingerprints.firstOrNull ??
        queueSnapshot.nextSourceFingerprint;

    return nextFingerprint == null
        ? null
        : _library.playableTrack(nextFingerprint);
  }

  /// Whether a track was played before the current one: "previous" goes back to it.
  bool get hasPrevious => queue.hasPrevious(_library);

  /// The equalizer of the current player, on Android.
  AndroidEqualizer? get equalizer => engine.equalizer;

  /// The chance [track] has of being drawn among the tracks of the source. Null when it is not
  /// part of the source.
  double? probabilityOf(Track track) {
    return computeTrackProbability(track, queue.sourceTracks(_library));
  }

  /*==========================================================================*/
  /* Start                                                                    */
  /*==========================================================================*/

  Future<void> _initialize() async {
    engine
      ..onTrackCompleted = _onTrackCompleted
      ..onCrossfadeStarted = _onCrossfadeStarted
      ..onError = _onPlaybackError;

    _subscriptions
      ..add(engine.playingChanges.listen(_onPlayingChanged))
      ..add(
        libraryReader.changes
            .skip(1)
            .debounceTime(_libraryChangesDelay)
            .listen(_onLibraryChanged),
      );

    await libraryStore.ready;
    _restoreSession(sessionStorage.read());
  }

  /// Takes back the playback of the last launch, loaded and paused: play starts it at once.
  void _restoreSession(PlaybackSession? session) {
    _isSessionRestored = true;
    if (session == null) return;

    queue.restore(session.queue);
    _publishQueue();
    _announceCurrentTrack();

    final currentFingerprint = queue.currentFingerprint;
    if (currentFingerprint == null) return;

    unawaited(
      _loadTrack(
        currentFingerprint,
        position: session.position,
        autoPlay: false,
      ),
    );
  }

  /// Applies the settings that change the playback.
  void applySettings(AppSettings settings) {
    engine.crossfadeDuration = settings.crossfade;
    engine.applyEqualizer(
      isEnabled: settings.isEqualizerEnabled,
      gains: settings.equalizerGains,
    );

    if (queue.librarySort == settings.trackSort) return;
    queue.librarySort = settings.trackSort;
    queue.forgetNextSourceTrack();
    unawaited(_prepareNextTrack());
  }

  /*==========================================================================*/
  /* Commands                                                                 */
  /*==========================================================================*/

  /// Plays the current track, or the whole library at random when there is none.
  Future<void> play() async {
    await ready;
    _onUserCommand();

    if (engine.currentFingerprint != null) {
      _shouldPlay = true;
      engine.play();
      return;
    }

    final currentFingerprint = queue.currentFingerprint;
    if (currentFingerprint == null ||
        _library.playableTrack(currentFingerprint) == null) {
      await playSource(const PlaybackSource.library(), isShuffleEnabled: true);
      return;
    }

    await _loadTrack(
      currentFingerprint,
      position: _pendingPosition ?? Duration.zero,
      autoPlay: true,
    );
  }

  Future<void> pause() async {
    _shouldPlay = false;
    await engine.pause();
  }

  /// Stops the playback and frees the players: the notification goes away.
  Future<void> stop() async {
    _shouldPlay = false;
    _pausedTimeout?.cancel();
    _pendingPosition = _currentTrackPosition;

    _saveSession();
    _loadGeneration++;
    await engine.stop();
  }

  Future<void> seek(Duration position) async {
    if (engine.currentFingerprint == null) {
      _pendingPosition = position;
      return;
    }

    await engine.seek(position);
  }

  Future<void> skipToNext() async {
    await ready;
    _onUserCommand();
    await _moveToNext(autoPlay: true);
  }

  /// Goes back to the track played before. A track already well started, or the first one played,
  /// starts again instead.
  Future<void> skipToPrevious() async {
    await ready;
    _onUserCommand();

    final isAtStartOfTrack =
        _currentTrackPosition <= Constantes.restartTrackThreshold;
    final previousFingerprint = isAtStartOfTrack
        ? queue.moveToPrevious(_library)
        : null;
    if (previousFingerprint == null) {
      await _playCurrentTrackFromStart();
      return;
    }

    await _loadTrack(previousFingerprint, autoPlay: true);
  }

  /// Plays the current track from its start, even when it is paused: like "next", "previous"
  /// always starts the playback, otherwise a press on the widget would show nothing.
  Future<void> _playCurrentTrackFromStart() async {
    if (queue.currentFingerprint == null) return;

    await seek(Duration.zero);
    await play();
  }

  /// Plays [source], from [firstFingerprint] or from its first track (in order) or a track drawn
  /// (at random).
  Future<void> playSource(
    PlaybackSource source, {
    String? firstFingerprint,
    bool? isShuffleEnabled,
  }) async {
    await ready;
    _onUserCommand();

    final firstTrack = queue.start(
      source,
      _library,
      firstFingerprint: firstFingerprint,
      isShuffleEnabled: isShuffleEnabled,
    );
    _publishQueue();
    if (firstTrack == null) return;

    _pendingPosition = null;
    await _loadTrack(firstTrack, autoPlay: true);
  }

  void setShuffleEnabled(bool isShuffleEnabled) {
    queue.setShuffleEnabled(isShuffleEnabled);
    _onQueueChanged();
  }

  void setRepeatMode(PlaybackRepeatMode repeatMode) {
    queue.setRepeatMode(repeatMode);
    _onQueueChanged();
  }

  /// Changes the frequency of a track. Returns the track changed, null when it is unknown.
  Track? changeFrequency(String fingerprint, int levelChange) {
    return changeFrequencies([fingerprint], levelChange).firstOrNull;
  }

  /// Changes the frequency of several tracks at once. Returns the tracks the library knows.
  List<Track> changeFrequencies(List<String> fingerprints, int levelChange) {
    final changedTracks = trackRepository.changeWeights(
      fingerprints,
      levelChange,
    );

    /* The library reaches the readers a moment later: the current track is shown at once */
    for (final track in changedTracks) {
      if (track.fingerprint == queue.currentFingerprint) {
        _currentTracks.add(track);
      }
    }

    return changedTracks;
  }

  /// Pauses the playback in [duration].
  void startSleepTimer(Duration duration) {
    sleepTimer.start(duration);
    unawaited(_prepareNextTrack());
  }

  /// Pauses at the end of the current track: the next one must not fade in.
  void stopAtEndOfTrack() {
    sleepTimer.stopAtEndOfTrack();
    unawaited(_prepareNextTrack());
  }

  void cancelSleepTimer() {
    sleepTimer.cancel();
    unawaited(_prepareNextTrack());
  }

  /*==========================================================================*/
  /* "À suivre"                                                               */
  /*==========================================================================*/

  void playNext(List<String> fingerprints) {
    queue.playNext(fingerprints);
    _onQueueChanged();
  }

  void addToUpNext(List<String> fingerprints) {
    queue.addToUpNext(fingerprints);
    _onQueueChanged();
  }

  void removeFromUpNext(int index) {
    queue.removeFromUpNext(index);
    _onQueueChanged();
  }

  void moveInUpNext(int oldIndex, int newIndex) {
    queue.moveInUpNext(oldIndex, newIndex);
    _onQueueChanged();
  }

  void clearUpNext() {
    queue.clearUpNext();
    _onQueueChanged();
  }

  Future<void> jumpToUpNext(int index) async {
    _onUserCommand();
    final fingerprint = queue.jumpToUpNext(index);
    if (fingerprint == null) return;

    await _loadTrack(fingerprint, autoPlay: true);
  }

  /*==========================================================================*/
  /* Tracks                                                                   */
  /*==========================================================================*/

  /// Loads [fingerprint] in the engine, from [position], and plays it when [autoPlay].
  Future<void> _loadTrack(
    String fingerprint, {
    Duration position = Duration.zero,
    required bool autoPlay,
  }) async {
    final generation = ++_loadGeneration;
    _shouldPlay = autoPlay;

    /* Kept until the track is loaded: a save meanwhile keeps the position */
    _pendingPosition = position;
    _onTrackStarted(fingerprint);

    final track = _library.playableTrack(fingerprint);
    if (track == null) {
      await _recoverFromError(fingerprint);
      return;
    }

    /* A player keeps playing the track it loads: a track loaded paused must be paused first */
    if (!autoPlay) await engine.pause();

    final isLoaded = await _tryLoad(track, position, generation);
    if (!isLoaded || generation != _loadGeneration) return;

    _pendingPosition = null;
    if (_shouldPlay) engine.play();
    unawaited(_prepareNextTrack());
  }

  /// Loads a track in the engine. Returns false when it failed, or when a newer load replaced it.
  Future<bool> _tryLoad(Track track, Duration position, int generation) async {
    try {
      final source = await audioSources.build(track);
      if (generation != _loadGeneration) return false;

      await engine.load(track.fingerprint, source, position: position);
      if (_retriedFingerprint != track.fingerprint) _retriedFingerprint = null;
      return true;
    } on PlayerInterruptedException {
      return false;
    } catch (error) {
      if (generation != _loadGeneration) return false;

      debugPrint('Failed to load ${track.fingerprint}: $error');
      await _recoverFromError(track.fingerprint);
      return false;
    }
  }

  /// Loads in advance the track that follows, so that it starts at once or fades in. None is
  /// loaded when the current track repeats or when the playback pauses at its end.
  Future<void> _prepareNextTrack() async {
    final generation = _loadGeneration;
    final nextFingerprint = queue.prepareNext(_library);
    _publishQueue();

    final nextTrack = nextFingerprint == null
        ? null
        : _library.playableTrack(nextFingerprint);
    final isNextNeeded =
        queue.snapshot.repeatMode != PlaybackRepeatMode.one &&
        !sleepTimer.state.endsWithTrack;
    if (nextTrack == null || !isNextNeeded) {
      await engine.clearPreparedNext();
      return;
    }

    if (engine.preparedFingerprint == nextTrack.fingerprint) return;
    await _tryPrepare(nextTrack, generation);
  }

  Future<void> _tryPrepare(Track track, int generation) async {
    try {
      final source = await audioSources.build(track);
      if (generation != _loadGeneration) return;

      await engine.prepareNext(track.fingerprint, source);
    } on PlayerInterruptedException {
      return;
    } catch (error) {
      /* Tried again when its turn comes, where its error is handled */
      debugPrint('Failed to prepare ${track.fingerprint}: $error');
    }
  }

  /// Moves to the next track: the one loaded in advance when it is the right one.
  Future<void> _moveToNext({required bool autoPlay}) async {
    final nextFingerprint = queue.moveToNext(_library);
    if (nextFingerprint == null) {
      await _stopAtEndOfSource();
      return;
    }

    if (engine.preparedFingerprint != nextFingerprint) {
      await _loadTrack(nextFingerprint, autoPlay: autoPlay);
      return;
    }

    _loadGeneration++;
    _shouldPlay = autoPlay;
    engine.switchToPreparedNext(autoPlay: autoPlay);
    _onTrackStarted(nextFingerprint);
    unawaited(_prepareNextTrack());
  }

  /// The source played in order is over: the last track stays, paused at its start.
  Future<void> _stopAtEndOfSource() async {
    _shouldPlay = false;
    _publishQueue();
    await engine.pause();
    await engine.seek(Duration.zero);
  }

  void _onTrackStarted(String fingerprint) {
    _playCounter.startTrack(fingerprint, isPlaying: engine.isPlaying);
    _publishQueue();
    _announceCurrentTrack();
    _saveSession();
  }

  /*==========================================================================*/
  /* Events of the engine                                                     */
  /*==========================================================================*/

  void _onTrackCompleted() {
    _playCounter.completeTrack();

    if (sleepTimer.consumeEndOfTrack()) {
      unawaited(_moveToNext(autoPlay: false));
      return;
    }
    if (queue.snapshot.repeatMode == PlaybackRepeatMode.one) {
      unawaited(_restartCurrentTrack());
      return;
    }

    unawaited(_moveToNext(autoPlay: true));
  }

  Future<void> _restartCurrentTrack() async {
    await engine.seek(Duration.zero);
    engine.play();

    final fingerprint = queue.currentFingerprint;
    if (fingerprint == null) return;

    _playCounter.startTrack(fingerprint, isPlaying: true);
  }

  /// The next track fades in: the queue follows the engine.
  void _onCrossfadeStarted() {
    _playCounter.completeTrack();
    _loadGeneration++;

    final engineFingerprint = engine.currentFingerprint;
    final nextFingerprint = queue.moveToNext(_library);
    if (nextFingerprint == null || nextFingerprint != engineFingerprint) {
      /* The queue changed while the next track was loading: it wins */
      unawaited(
        nextFingerprint == null
            ? _stopAtEndOfSource()
            : _loadTrack(nextFingerprint, autoPlay: true),
      );
      return;
    }

    _onTrackStarted(nextFingerprint);
    unawaited(_prepareNextTrack());
  }

  void _onPlayingChanged(bool isPlaying) {
    _pausedTimeout?.cancel();
    _sessionSaveTimer?.cancel();

    if (isPlaying) {
      _playCounter.resume();
      _sessionSaveTimer = Timer.periodic(
        _sessionSaveInterval,
        (_) => _saveSession(),
      );
      return;
    }

    _playCounter.pause();
    _saveSession();
    if (engine.currentFingerprint != null) {
      _pausedTimeout = Timer(Constantes.pausedPlaybackTimeout, stop);
    }
  }

  void _onPlaybackError(String fingerprint, PlayerException error) {
    debugPrint('Playback of $fingerprint failed: $error');
    unawaited(_recoverFromError(fingerprint));
  }

  /// A track of the server is tried once more with a new access: the old one may have expired.
  /// Otherwise the next track starts, until too many failed one after the other.
  Future<void> _recoverFromError(String fingerprint) async {
    if (fingerprint != queue.currentFingerprint) return;

    final track = _library.playableTrack(fingerprint);
    if (track != null &&
        !track.isStoredOnDevice &&
        _retriedFingerprint != fingerprint) {
      _retriedFingerprint = fingerprint;
      streamTokenService.forget();
      await _loadTrack(
        fingerprint,
        position: _currentTrackPosition,
        autoPlay: _shouldPlay,
      );
      return;
    }

    _consecutiveErrorCount++;
    if (_consecutiveErrorCount < _maximumConsecutiveErrors) {
      await _moveToNext(autoPlay: _shouldPlay);
      return;
    }

    _consecutiveErrorCount = 0;
    _errors.add(
      'Impossible de lire les musiques : vérifiez les fichiers ou la connexion.',
    );
    await pause();
  }

  void _onPlayCounted(String fingerprint) {
    _consecutiveErrorCount = 0;
    trackRepository.recordPlay(fingerprint);
  }

  /*==========================================================================*/
  /* Changes of the library and of the queue                                  */
  /*==========================================================================*/

  void _onLibraryChanged(PlayableLibrary library) {
    final currentFingerprint = engine.currentFingerprint;
    if (currentFingerprint != null &&
        library.playableTrack(currentFingerprint) == null) {
      /* The current track was hidden, or is out of reach: the next one plays, or stays paused like
         it. The system also pauses the engine by itself, as when a headset is unplugged */
      unawaited(_moveToNext(autoPlay: engine.isPlaying));
      return;
    }

    _announceCurrentTrack();
    unawaited(_prepareNextTrack());
  }

  void _onQueueChanged() {
    _publishQueue();
    _saveSession();
    unawaited(_prepareNextTrack());
  }

  void _onUserCommand() {
    _consecutiveErrorCount = 0;
    _retriedFingerprint = null;
  }

  void _publishQueue() {
    if (queue.snapshot == _queueSnapshots.value) return;

    _queueSnapshots.add(queue.snapshot);
  }

  /// Shows the current track, when it changed: another track, or other tags or frequency.
  void _announceCurrentTrack() {
    final fingerprint = queue.currentFingerprint;
    final track = fingerprint == null
        ? null
        : _library.playableTrack(fingerprint);
    if (track == _currentTracks.value) return;

    _currentTracks.add(track);
  }

  void _saveSession() {
    if (!_isSessionRestored) return;

    unawaited(
      sessionStorage.write(
        PlaybackSession(queue: queue.snapshot, position: _currentTrackPosition),
      ),
    );
  }

  Future<void> dispose() async {
    _pausedTimeout?.cancel();
    _sessionSaveTimer?.cancel();
    _playCounter.dispose();
    sleepTimer.dispose();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _queueSnapshots.close();
    await _currentTracks.close();
    await _errors.close();
    await engine.dispose();
  }
}
