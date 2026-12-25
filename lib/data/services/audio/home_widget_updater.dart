import 'package:anthos_android/anthos_android.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/utils/frequency_text.dart';
import 'package:flutter/foundation.dart';

/// Shows the current track, the playback and the frequency on the widget of the Android home
/// screen. Sends nothing when nothing changed: each update redraws the widget.
class HomeWidgetUpdater {
  bool get _isSupported {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  Object? _lastStateKey;

  void update({
    required Track? track,
    required bool isPlaying,
    required double? probability,
  }) {
    if (!_isSupported) return;

    final state = _buildState(track, isPlaying, probability);
    final stateKey = (
      state.hasTrack,
      state.isPlaying,
      state.title,
      state.artist,
      state.frequencyText,
      state.isMinimumFrequency,
      state.isMaximumFrequency,
    );
    if (stateKey == _lastStateKey) return;

    _lastStateKey = stateKey;
    AnthosAndroid.updateWidget(state).catchError((Object error) {
      debugPrint('Failed to update the home widget: $error');
    });
  }

  AndroidWidgetState _buildState(
    Track? track,
    bool isPlaying,
    double? probability,
  ) {
    if (track == null) {
      return const AndroidWidgetState(
        hasTrack: false,
        isPlaying: false,
        title: 'Anthos',
        artist: 'Appuyez sur lecture pour lancer l\'aléatoire',
        frequencyText: '',
        isMinimumFrequency: false,
        isMaximumFrequency: false,
      );
    }

    return AndroidWidgetState(
      hasTrack: true,
      isPlaying: isPlaying,
      title: track.title,
      artist: track.displayArtist,
      frequencyText: describeFrequency(track.weightLevel, probability),
      isMinimumFrequency: WeightLevel.isMinimum(track.weightLevel),
      isMaximumFrequency: WeightLevel.isMaximum(track.weightLevel),
    );
  }
}
