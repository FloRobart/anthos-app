import 'dart:async';

import 'package:anthos_app/config/constantes.dart';

/// Counts a play of a track once it has been listened to for [Constantes.playCountThreshold], or
/// until its end for a shorter track. The time counts only while the track plays.
class PlayCounter {
  PlayCounter({required this.onPlayCounted});

  final void Function(String fingerprint) onPlayCounted;

  final Stopwatch _listenedTime = Stopwatch();
  String? _fingerprint;
  bool _isCounted = false;
  Timer? _timer;

  /// A new track starts: its time starts from zero.
  void startTrack(String fingerprint, {required bool isPlaying}) {
    _timer?.cancel();
    _listenedTime
      ..stop()
      ..reset();
    _fingerprint = fingerprint;
    _isCounted = false;

    if (isPlaying) resume();
  }

  void resume() {
    if (_fingerprint == null || _isCounted || _listenedTime.isRunning) return;

    _listenedTime.start();
    _timer = Timer(
      Constantes.playCountThreshold - _listenedTime.elapsed,
      _count,
    );
  }

  void pause() {
    _listenedTime.stop();
    _timer?.cancel();
  }

  /// The track was played until its end: it counts, even when shorter than the threshold.
  void completeTrack() => _count();

  void dispose() => _timer?.cancel();

  void _count() {
    final fingerprint = _fingerprint;
    if (fingerprint == null || _isCounted) return;

    _isCounted = true;
    pause();
    onPlayCounted(fingerprint);
  }
}
