import 'package:flutter/services.dart';

/// What the home screen widget shows: the current track and its frequency.
class AndroidWidgetState {
  const AndroidWidgetState({
    required this.hasTrack,
    required this.isPlaying,
    required this.title,
    required this.artist,
    required this.frequencyText,
    required this.isMinimumFrequency,
    required this.isMaximumFrequency,
  });

  final bool hasTrack;
  final bool isPlaying;
  final String title;
  final String artist;

  /// The frequency of the track, already written for the user: "Fréquence +3 · 4,2 %".
  final String frequencyText;
  final bool isMinimumFrequency;
  final bool isMaximumFrequency;

  Map<String, Object> toMap() {
    return {
      'hasTrack': hasTrack,
      'isPlaying': isPlaying,
      'title': title,
      'artist': artist,
      'frequencyText': frequencyText,
      'isMinimumFrequency': isMinimumFrequency,
      'isMaximumFrequency': isMaximumFrequency,
    };
  }

  @override
  bool operator ==(Object other) {
    return other is AndroidWidgetState &&
        other.hasTrack == hasTrack &&
        other.isPlaying == isPlaying &&
        other.title == title &&
        other.artist == artist &&
        other.frequencyText == frequencyText &&
        other.isMinimumFrequency == isMinimumFrequency &&
        other.isMaximumFrequency == isMaximumFrequency;
  }

  @override
  int get hashCode => Object.hash(
    hasTrack,
    isPlaying,
    title,
    artist,
    frequencyText,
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

  /// Shows [state] on every home screen widget of Anthos.
  static Future<void> updateWidget(AndroidWidgetState state) {
    return _channel.invokeMethod<void>('updateWidget', state.toMap());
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
