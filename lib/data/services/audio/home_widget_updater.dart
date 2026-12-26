import 'dart:async';

import 'package:anthos_android/anthos_android.dart';
import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/utils/frequency_text.dart';
import 'package:flutter/foundation.dart';

/// Shows the current track, its cover, the playback and the frequency on the widget of the Android
/// home screen. Sends nothing when nothing changed: each update redraws the widget.
class HomeWidgetUpdater {
  HomeWidgetUpdater({required this.coverRepository});

  final CoverRepository coverRepository;

  AndroidWidgetState? _lastState;

  /// The track whose cover the widget already has.
  String? _sentCoverFingerprint;

  bool get _isSupported {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  void update({
    required Track? track,
    required bool isPlaying,
    required bool hasPrevious,
    required double? probability,
  }) {
    if (!_isSupported) return;

    final state = _buildState(track, isPlaying, hasPrevious, probability);
    _send(state, _findUnsentCover(track));
  }

  /// Reads the cover of [track], then shows it, unless another track started meanwhile.
  Future<void> showCover(Track track, {required bool canStream}) async {
    if (!_isSupported) return;

    await coverRepository.loadCover(
      track,
      CoverSize.large,
      canStream: canStream,
    );

    final state = _lastState;
    if (state == null || state.trackKey != track.fingerprint) return;

    _send(state, _findUnsentCover(track));
  }

  /// Reads the cover of the next track in advance: without it, the widget would show the image of the
  /// tracks without cover for a moment, at the start of each track.
  void prepareCover(Track nextTrack, {required bool canStream}) {
    if (!_isSupported) return;

    unawaited(
      coverRepository.loadCover(
        nextTrack,
        CoverSize.large,
        canStream: canStream,
      ),
    );
  }

  void _send(AndroidWidgetState state, Uint8List? cover) {
    if (state == _lastState && cover == null) return;

    _lastState = state;
    if (cover != null) _sentCoverFingerprint = state.trackKey;

    unawaited(
      AnthosAndroid.updateWidget(state, cover: cover).catchError((
        Object error,
      ) {
        debugPrint('Failed to update the home widget: $error');
      }),
    );
  }

  /// The cover of [track], when it is in memory and the widget does not have it yet: sent with the
  /// texts, it replaces the former one at the same time as them.
  Uint8List? _findUnsentCover(Track? track) {
    if (track == null || track.fingerprint == _sentCoverFingerprint) {
      return null;
    }

    final cover = coverRepository.readCachedCover(track, CoverSize.large);
    return cover == null || cover.isEmpty ? null : cover;
  }

  AndroidWidgetState _buildState(
    Track? track,
    bool isPlaying,
    bool hasPrevious,
    double? probability,
  ) {
    if (track == null) {
      return const AndroidWidgetState(
        trackKey: null,
        isPlaying: false,
        hasPrevious: false,
        title: 'Anthos',
        artist: 'Appuyez sur lecture pour lancer l\'aléatoire',
        frequencyLevel: '',
        probability: '',
        isMinimumFrequency: false,
        isMaximumFrequency: false,
      );
    }

    return AndroidWidgetState(
      trackKey: track.fingerprint,
      isPlaying: isPlaying,
      hasPrevious: hasPrevious,
      title: track.title,
      artist: track.displayArtist,
      frequencyLevel: formatWeightLevel(track.weightLevel),
      probability: probability == null ? '' : formatProbability(probability),
      isMinimumFrequency: WeightLevel.isMinimum(track.weightLevel),
      isMaximumFrequency: WeightLevel.isMaximum(track.weightLevel),
    );
  }
}
