import 'dart:async';
import 'dart:math';

import 'package:anthos_app/data/services/audio/crossfade.dart';
import 'package:anthos_app/data/services/audio/playback_deck.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

/* A crossfade never takes more than this share of a track: a short track is still heard */
const int _crossfadeShareOfTrack = 3;

/// Plays the tracks with two players: one plays the current track while the other holds the next
/// one ready, so that it starts at once, or fades in over the end of the current one.
class PlaybackEngine {
  PlaybackEngine({required bool hasEqualizer})
    : _decks = [
        PlaybackDeck(hasEqualizer: hasEqualizer),
        PlaybackDeck(hasEqualizer: hasEqualizer),
      ] {
    _activeDecks = BehaviorSubject.seeded(_decks.first);
    _listenToActiveDeck();
  }

  final List<PlaybackDeck> _decks;
  late final BehaviorSubject<PlaybackDeck> _activeDecks;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  Crossfade? _crossfade;

  /// Time during which a track fades out while the next one fades in. Zero: no crossfade.
  Duration crossfadeDuration = Duration.zero;

  /// Called when the current track ends without crossfade: the next one must start.
  void Function()? onTrackCompleted;

  /// Called when the next track starts fading in: it is the current track from now on.
  void Function()? onCrossfadeStarted;

  /// Called when the current track cannot be played anymore: its file is missing, or the network
  /// is lost.
  void Function(String fingerprint, PlayerException error)? onError;

  PlaybackDeck get _activeDeck => _activeDecks.value;

  PlaybackDeck get _standbyDeck =>
      _decks.firstWhere((deck) => deck != _activeDeck);

  AudioPlayer get _player => _activeDeck.player;

  /*==========================================================================*/
  /* State                                                                    */
  /*==========================================================================*/

  String? get currentFingerprint => _activeDeck.loadedFingerprint;

  /// The track loaded in advance to follow the current one, null when there is none.
  String? get preparedFingerprint {
    return _crossfade == null ? _standbyDeck.loadedFingerprint : null;
  }

  bool get isPlaying => _player.playing;

  ProcessingState get processingState => _player.processingState;

  Duration get position => _player.position;

  Duration get bufferedPosition => _player.bufferedPosition;

  Duration? get duration => _player.duration;

  /// The events of the player of the current track, whichever it is.
  Stream<PlaybackEvent> get playbackEvents {
    return _activeDecks.switchMap((deck) => deck.player.playbackEventStream);
  }

  Stream<bool> get playingChanges {
    return _activeDecks.switchMap((deck) => deck.player.playingStream);
  }

  Stream<Duration> get positionChanges {
    return _activeDecks.switchMap((deck) => deck.player.positionStream);
  }

  /// The equalizer of the current player: its bands are known once a track is loaded.
  AndroidEqualizer? get equalizer => _activeDeck.equalizer;

  /*==========================================================================*/
  /* Commands                                                                 */
  /*==========================================================================*/

  /// Loads a track in the current player, ready to play from [position]. Throws a
  /// [PlayerException] when it cannot be loaded.
  Future<void> load(
    String fingerprint,
    AudioSource source, {
    Duration position = Duration.zero,
  }) async {
    _crossfade?.finish();
    await _activeDeck.load(fingerprint, source, position: position);
  }

  /// Loads in advance the track that follows the current one. Waits for the end of a crossfade:
  /// the other player is busy until then.
  Future<void> prepareNext(String fingerprint, AudioSource source) async {
    await _crossfade?.finished;

    final deck = _standbyDeck;
    if (deck.loadedFingerprint == fingerprint) return;

    await deck.load(fingerprint, source);
  }

  /// Forgets the track loaded in advance: the next track changed.
  Future<void> clearPreparedNext() async {
    if (_crossfade != null) return;

    await _standbyDeck.unload();
  }

  /// Makes the track loaded in advance the current one, and plays it when [autoPlay]. Returns
  /// false when there is none.
  bool switchToPreparedNext({required bool autoPlay}) {
    _crossfade?.finish();
    final nextDeck = _standbyDeck;
    if (!nextDeck.isLoaded) return false;

    final previousDeck = _activeDeck;
    _activeDecks.add(nextDeck);
    unawaited(previousDeck.unload());
    if (autoPlay) play();

    return true;
  }

  /// Starts the playback. The future of play() completes only at the next pause: it is not awaited.
  void play() => unawaited(_player.play());

  Future<void> pause() async {
    _crossfade?.finish();
    await _player.pause();
  }

  Future<void> seek(Duration position) async {
    _crossfade?.finish();
    await _player.seek(position);
  }

  /// Stops both players and frees their tracks.
  Future<void> stop() async {
    _crossfade?.finish();
    await Future.wait([for (final deck in _decks) deck.unload()]);
  }

  /// Sets the equalizer of both players like the settings.
  void applyEqualizer({required bool isEnabled, required List<double> gains}) {
    for (final deck in _decks) {
      unawaited(deck.applyEqualizer(isEnabled: isEnabled, gains: gains));
    }
  }

  Future<void> dispose() async {
    _crossfade?.finish();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _activeDecks.close();
    await Future.wait([for (final deck in _decks) deck.dispose()]);
  }

  /*==========================================================================*/
  /* End of the tracks                                                        */
  /*==========================================================================*/

  void _listenToActiveDeck() {
    _subscriptions.add(
      _activeDecks
          .switchMap((deck) => deck.player.processingStateStream)
          .listen(_onProcessingStateChanged),
    );
    _subscriptions.add(
      _activeDecks
          .switchMap((deck) => deck.player.createPositionStream())
          .listen(_startCrossfadeIfTime),
    );

    for (final deck in _decks) {
      _subscriptions.add(
        deck.player.errorStream.listen((error) => _onError(deck, error)),
      );
    }
  }

  void _onProcessingStateChanged(ProcessingState state) {
    if (state != ProcessingState.completed || !_activeDeck.isLoaded) return;

    onTrackCompleted?.call();
  }

  /// Starts the crossfade when the end of the current track is near and the next one is ready.
  void _startCrossfadeIfTime(Duration position) {
    final trackDuration = duration;
    if (_crossfade != null || trackDuration == null || !isPlaying) return;
    if (crossfadeDuration <= Duration.zero || !_standbyDeck.isLoaded) return;

    final fadeDuration = Duration(
      milliseconds: min(
        crossfadeDuration.inMilliseconds,
        trackDuration.inMilliseconds ~/ _crossfadeShareOfTrack,
      ),
    );
    if (trackDuration - position > fadeDuration) return;

    _startCrossfade(fadeDuration);
  }

  void _startCrossfade(Duration fadeDuration) {
    final outgoingDeck = _activeDeck;
    final incomingDeck = _standbyDeck;

    final crossfade = Crossfade(
      outgoingDeck: outgoingDeck,
      incomingDeck: incomingDeck,
      duration: fadeDuration,
      onFinished: () => _crossfade = null,
    );
    _crossfade = crossfade;

    unawaited(incomingDeck.player.setVolume(0));
    _activeDecks.add(incomingDeck);
    play();
    crossfade.start();

    onCrossfadeStarted?.call();
  }

  void _onError(PlaybackDeck deck, PlayerException error) {
    final fingerprint = deck.loadedFingerprint;
    if (fingerprint == null) return;

    if (deck != _activeDeck) {
      /* The track loaded in advance is lost: it is loaded again when its turn comes, instead of
         starting in silence */
      unawaited(deck.unload());
      return;
    }

    onError?.call(fingerprint, error);
  }
}
