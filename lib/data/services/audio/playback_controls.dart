import 'package:audio_service/audio_service.dart';

/// Names of the actions of the notification and of the widget that change the frequency of the
/// current track. The widget of Android sends the same names.
abstract final class FrequencyActions {
  static const String up = 'frequency_up';
  static const String down = 'frequency_down';
}

/// The buttons of the notification: the frequency of the track on both sides of the usual ones.
abstract final class PlaybackControls {
  /// The buttons, the one of [litAction] lit: the user has just pressed it.
  static List<MediaControl> build({
    required bool isPlaying,
    String? litAction,
  }) {
    return [
      _buildFrequencyDown(isLit: litAction == FrequencyActions.down),
      MediaControl.skipToPrevious,
      isPlaying ? MediaControl.pause : MediaControl.play,
      MediaControl.skipToNext,
      _buildFrequencyUp(isLit: litAction == FrequencyActions.up),
    ];
  }

  static MediaControl _buildFrequencyDown({required bool isLit}) {
    return MediaControl.custom(
      androidIcon: isLit
          ? 'drawable/ic_frequency_down_lit'
          : 'drawable/ic_frequency_down',
      label: 'Moins souvent',
      name: FrequencyActions.down,
    );
  }

  static MediaControl _buildFrequencyUp({required bool isLit}) {
    return MediaControl.custom(
      androidIcon: isLit
          ? 'drawable/ic_frequency_up_lit'
          : 'drawable/ic_frequency_up',
      label: 'Plus souvent',
      name: FrequencyActions.up,
    );
  }

  /// The buttons of the small notification: previous, play or pause, next. Only Android 12 and
  /// older read these indexes, whose notification holds these three buttons alone: "−" and "+" do
  /// not count.
  static const List<int> compactIndices = [0, 1, 2];

  static const Set<MediaAction> systemActions = {
    MediaAction.seek,
    MediaAction.seekForward,
    MediaAction.seekBackward,
  };
}
