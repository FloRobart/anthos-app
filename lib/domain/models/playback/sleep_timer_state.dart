/// The sleep timer: the playback pauses at [endsAt], or at the end of the current track.
class SleepTimerState {
  const SleepTimerState({this.endsAt, this.endsWithTrack = false});

  const SleepTimerState.off() : endsAt = null, endsWithTrack = false;

  final DateTime? endsAt;
  final bool endsWithTrack;

  bool get isActive => endsAt != null || endsWithTrack;
}
