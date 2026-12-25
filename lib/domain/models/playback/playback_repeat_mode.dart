/// What happens at the end of a track: the random playback never ends, so only the playback in
/// order uses [all].
enum PlaybackRepeatMode {
  /// The playback in order stops after the last track of the source.
  off,

  /// The playback in order starts the source again after its last track.
  all,

  /// The current track plays again and again.
  one;

  static PlaybackRepeatMode fromName(String? name) {
    return PlaybackRepeatMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => PlaybackRepeatMode.off,
    );
  }
}
