import 'dart:async';

import 'package:anthos_app/domain/models/playback/sleep_timer_state.dart';
import 'package:rxdart/rxdart.dart';

/// Pauses the playback after a time chosen by the user, or at the end of the current track.
class SleepTimer {
  SleepTimer({required this.onExpired});

  /// Called when the time is over: the playback must pause.
  final void Function() onExpired;

  final BehaviorSubject<SleepTimerState> _states = BehaviorSubject.seeded(
    const SleepTimerState.off(),
  );
  Timer? _timer;

  SleepTimerState get state => _states.value;

  Stream<SleepTimerState> get states => _states.stream;

  /// Pauses the playback in [duration].
  void start(Duration duration) {
    _timer?.cancel();
    _timer = Timer(duration, _expire);
    _states.add(SleepTimerState(endsAt: DateTime.now().add(duration)));
  }

  /// Pauses the playback at the end of the current track.
  void stopAtEndOfTrack() {
    _timer?.cancel();
    _states.add(const SleepTimerState(endsWithTrack: true));
  }

  void cancel() {
    _timer?.cancel();
    _states.add(const SleepTimerState.off());
  }

  /// Tells whether the playback must pause now that a track ended, and turns the timer off then.
  bool consumeEndOfTrack() {
    if (!state.endsWithTrack) return false;

    cancel();
    return true;
  }

  void dispose() {
    _timer?.cancel();
    _states.close();
  }

  void _expire() {
    _states.add(const SleepTimerState.off());
    onExpired();
  }
}
