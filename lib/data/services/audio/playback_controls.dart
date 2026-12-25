import 'package:audio_service/audio_service.dart';

/// Names of the actions of the notification and of the widget that change the frequency of the
/// current track. The widget of Android sends the same names.
abstract final class FrequencyActions {
  static const String up = 'frequency_up';
  static const String down = 'frequency_down';
}

/// The buttons of the notification: the frequency of the track on both sides of the usual ones.
abstract final class PlaybackControls {
  static final MediaControl frequencyDown = MediaControl.custom(
    androidIcon: 'drawable/ic_frequency_down',
    label: 'Moins souvent',
    name: FrequencyActions.down,
  );

  static final MediaControl frequencyUp = MediaControl.custom(
    androidIcon: 'drawable/ic_frequency_up',
    label: 'Plus souvent',
    name: FrequencyActions.up,
  );

  static List<MediaControl> build({required bool isPlaying}) {
    return [
      frequencyDown,
      MediaControl.skipToPrevious,
      isPlaying ? MediaControl.pause : MediaControl.play,
      MediaControl.skipToNext,
      frequencyUp,
    ];
  }

  /// The buttons of the small notification: previous, play or pause, next.
  static const List<int> compactIndices = [1, 2, 3];

  static const Set<MediaAction> systemActions = {
    MediaAction.seek,
    MediaAction.seekForward,
    MediaAction.seekBackward,
  };
}
