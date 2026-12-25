import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// One of the two players of the playback: it plays the current track, or holds the next one
/// ready. Each has its own equalizer on Android, set like the other.
class PlaybackDeck {
  PlaybackDeck({required bool hasEqualizer})
    : equalizer = hasEqualizer ? AndroidEqualizer() : null {
    final equalizer = this.equalizer;

    player = AudioPlayer(
      audioPipeline: equalizer == null
          ? null
          : AudioPipeline(androidAudioEffects: [equalizer]),
    );
  }

  final AndroidEqualizer? equalizer;
  late final AudioPlayer player;

  /// The track loaded in the player, null when it holds none.
  String? loadedFingerprint;

  /* Number of the last load or unload: a load that waited gives up when a newer one came */
  int _requestCount = 0;

  /* The load that starts the native player, while it runs */
  Future<void>? _playerStart;

  bool get isLoaded => loadedFingerprint != null;

  /// Loads a track, ready to play from [position]. Throws a [PlayerInterruptedException] when a
  /// newer load or an unload replaced it.
  Future<void> load(
    String fingerprint,
    AudioSource source, {
    Duration position = Duration.zero,
  }) async {
    loadedFingerprint = null;
    final requestNumber = ++_requestCount;

    /* just_audio 0.10 can leave its player stuck when a load interrupts the one that starts its
       native player, as when a command comes while the application starts: such a load waits
       for the start to end */
    final playerStart = _playerStart;
    if (playerStart != null) {
      await playerStart;
      _throwIfReplaced(requestNumber);
    }

    final isStartingPlayer = player.processingState == ProcessingState.idle;
    final loading = player.setAudioSource(source, initialPosition: position);
    if (isStartingPlayer) unawaited(_followPlayerStart(loading));

    await loading;
    _throwIfReplaced(requestNumber);
    loadedFingerprint = fingerprint;
  }

  /// Stops the player and frees its track. A load waiting for its turn gives up.
  Future<void> unload() async {
    _requestCount++;
    loadedFingerprint = null;
    await player.stop();
  }

  Future<void> _followPlayerStart(Future<void> loading) async {
    /* The loads that wait only need the start to be over, whatever its result */
    final playerStart = loading.then<void>((_) {}, onError: (Object _) {});
    _playerStart = playerStart;

    await playerStart;
    if (identical(_playerStart, playerStart)) _playerStart = null;
  }

  void _throwIfReplaced(int requestNumber) {
    if (requestNumber == _requestCount) return;

    throw PlayerInterruptedException('Loading interrupted');
  }

  /// Sets the equalizer like the settings. Waits for the first track loaded: Android only gives
  /// the bands of its equalizer then.
  Future<void> applyEqualizer({
    required bool isEnabled,
    required List<double> gains,
  }) async {
    final equalizer = this.equalizer;
    if (equalizer == null) return;

    await equalizer.setEnabled(isEnabled);
    final parameters = await equalizer.parameters;

    for (var index = 0; index < parameters.bands.length; index++) {
      final gain = index < gains.length ? gains[index] : 0.0;
      await parameters.bands[index].setGain(
        gain.clamp(parameters.minDecibels, parameters.maxDecibels),
      );
    }
  }

  Future<void> dispose() => player.dispose();
}
