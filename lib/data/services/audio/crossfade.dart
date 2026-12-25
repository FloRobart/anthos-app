import 'dart:async';
import 'dart:math';

import 'package:anthos_app/data/services/audio/playback_deck.dart';

/* Time between two steps of the volumes: short enough for the ear not to hear the steps */
const Duration _volumeStep = Duration(milliseconds: 50);

/// Fades a track out while the next one fades in. The volumes follow an equal power curve, so
/// that the loudness stays the same in the middle of the fade.
class Crossfade {
  Crossfade({
    required this.outgoingDeck,
    required this.incomingDeck,
    required this.duration,
    required this.onFinished,
  });

  final PlaybackDeck outgoingDeck;
  final PlaybackDeck incomingDeck;
  final Duration duration;

  /// Called once the fade is over, or cut short.
  final void Function() onFinished;

  final Stopwatch _stopwatch = Stopwatch();
  final Completer<void> _finished = Completer();
  Timer? _timer;

  /// Completes once the fade is over: the outgoing player is free again.
  Future<void> get finished => _finished.future;

  void start() {
    _stopwatch.start();
    _timer = Timer.periodic(_volumeStep, (_) => _applyVolumes());
  }

  /// Ends the fade now: the outgoing track stops, the incoming one plays at full volume.
  void finish() {
    if (_timer == null) return;

    _timer?.cancel();
    _timer = null;
    _stopwatch.stop();

    incomingDeck.player.setVolume(1);
    outgoingDeck.unload().whenComplete(() => outgoingDeck.player.setVolume(1));
    onFinished();
    _finished.complete();
  }

  void _applyVolumes() {
    final progress = duration.inMilliseconds <= 0
        ? 1.0
        : _stopwatch.elapsedMilliseconds / duration.inMilliseconds;
    if (progress >= 1) {
      finish();
      return;
    }

    final angle = progress * pi / 2;
    outgoingDeck.player.setVolume(cos(angle));
    incomingDeck.player.setVolume(sin(angle));
  }
}
