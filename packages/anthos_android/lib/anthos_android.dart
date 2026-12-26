import 'package:flutter/services.dart';

/// What the home screen widget shows: the current track and its frequency.
class AndroidWidgetState {
  const AndroidWidgetState({
    required this.trackKey,
    required this.isPlaying,
    required this.hasPrevious,
    required this.title,
    required this.artist,
    required this.frequencyLevel,
    required this.probability,
    required this.isMinimumFrequency,
    required this.isMaximumFrequency,
  });

  /// What tells the current track from the others: the widget never shows the cover of another
  /// track. Null when nothing was ever played.
  final String? trackKey;
  final bool isPlaying;

  /// Whether the button "previous" has a track to go back to: it is greyed out otherwise.
  final bool hasPrevious;
  final String title;
  final String artist;

  /// The frequency of the track, already written for the user: "+3", and "4,2 %" of the draws.
  final String frequencyLevel;
  final String probability;
  final bool isMinimumFrequency;
  final bool isMaximumFrequency;

  Map<String, Object?> toMap() {
    return {
      'trackKey': trackKey,
      'isPlaying': isPlaying,
      'hasPrevious': hasPrevious,
      'title': title,
      'artist': artist,
      'frequencyLevel': frequencyLevel,
      'probability': probability,
      'isMinimumFrequency': isMinimumFrequency,
      'isMaximumFrequency': isMaximumFrequency,
    };
  }

  @override
  bool operator ==(Object other) {
    return other is AndroidWidgetState &&
        other.trackKey == trackKey &&
        other.isPlaying == isPlaying &&
        other.hasPrevious == hasPrevious &&
        other.title == title &&
        other.artist == artist &&
        other.frequencyLevel == frequencyLevel &&
        other.probability == probability &&
        other.isMinimumFrequency == isMinimumFrequency &&
        other.isMaximumFrequency == isMaximumFrequency;
  }

  @override
  int get hashCode => Object.hash(
    trackKey,
    isPlaying,
    hasPrevious,
    title,
    artist,
    frequencyLevel,
    probability,
    isMinimumFrequency,
    isMaximumFrequency,
  );
}

/// The Android features of Anthos, written in Kotlin in this plugin.
abstract final class AnthosAndroid {
  static const MethodChannel _channel = MethodChannel(
    'fr.florobart.anthos/android',
  );

  /// Reads the music files known by the MediaStore of the device: a JSON array encoded in UTF-8,
  /// decoded by the caller out of the main isolate. Each item holds the path, the size and the
  /// tags of one file.
  static Future<Uint8List> readAudioFiles() async {
    final bytes = await _channel.invokeMethod<Uint8List>('readAudioFiles');
    return bytes ?? Uint8List(0);
  }

  /// Reads the cover embedded in the music file at [path], as a JPEG image whose sides are at
  /// most [maxSize] pixels. Returns null when the file has no cover.
  static Future<Uint8List?> readCover(String path, int maxSize) {
    return _channel.invokeMethod<Uint8List>('readCover', {
      'path': path,
      'maxSize': maxSize,
    });
  }

  /// Shows [state] on every home screen widget of Anthos. [cover] is the image file of the cover of
  /// its track: given once, the widget keeps it.
  static Future<void> updateWidget(
    AndroidWidgetState state, {
    Uint8List? cover,
  }) {
    return _channel.invokeMethod<void>('updateWidget', {
      ...state.toMap(),
      'cover': cover,
    });
  }

  /// Whether the current network is paid by the amount of data, like the mobile data. Without any
  /// network, it counts as metered.
  static Future<bool> isActiveNetworkMetered() async {
    final isMetered = await _channel.invokeMethod<bool>(
      'isActiveNetworkMetered',
    );
    return isMetered ?? true;
  }
}
