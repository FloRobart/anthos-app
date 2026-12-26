import 'dart:convert';

import 'package:anthos_app/config/shared_preferences_keys.dart';
import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The playback as the user left it: the application takes it back at its next launch.
class PlaybackSession {
  const PlaybackSession({required this.queue, required this.position});

  final QueueSnapshot queue;
  final Duration position;
}

/// Keeps the [PlaybackSession] in the preferences of the device.
class PlaybackSessionStorage {
  const PlaybackSessionStorage({required this.preferences});

  final SharedPreferences preferences;

  static const String _sourceKey = 'source';
  static const String _isShuffleEnabledKey = 'isShuffleEnabled';
  static const String _repeatModeKey = 'repeatMode';
  static const String _currentKey = 'current';
  static const String _upNextKey = 'upNext';
  static const String _rewoundKey = 'rewound';
  static const String _nextSourceKey = 'nextSource';
  static const String _lastSourceKey = 'lastSource';
  static const String _historyKey = 'history';
  static const String _positionKey = 'positionMilliseconds';

  /// The session kept, null when there is none or when it cannot be read.
  PlaybackSession? read() {
    final text = preferences.getString(SharedPreferencesKeys.playbackSession);
    if (text == null) return null;

    try {
      return _decode(Map<String, dynamic>.from(jsonDecode(text) as Map));
    } catch (error) {
      return null;
    }
  }

  Future<void> write(PlaybackSession session) async {
    await preferences.setString(
      SharedPreferencesKeys.playbackSession,
      jsonEncode(_encode(session)),
    );
  }

  Map<String, dynamic> _encode(PlaybackSession session) {
    final queue = session.queue;

    return {
      _sourceKey: queue.source.encode(),
      _isShuffleEnabledKey: queue.isShuffleEnabled,
      _repeatModeKey: queue.repeatMode.name,
      _currentKey: queue.currentFingerprint,
      _upNextKey: queue.upNextFingerprints,
      _rewoundKey: queue.rewoundFingerprints,
      _nextSourceKey: queue.nextSourceFingerprint,
      _lastSourceKey: queue.lastSourceFingerprint,
      _historyKey: queue.historyFingerprints,
      _positionKey: session.position.inMilliseconds,
    };
  }

  PlaybackSession _decode(Map<String, dynamic> json) {
    return PlaybackSession(
      queue: QueueSnapshot(
        source: PlaybackSource.decode(json[_sourceKey] as String?),
        isShuffleEnabled: json[_isShuffleEnabledKey] as bool? ?? true,
        repeatMode: PlaybackRepeatMode.fromName(
          json[_repeatModeKey] as String?,
        ),
        currentFingerprint: json[_currentKey] as String?,
        upNextFingerprints: _readTexts(json[_upNextKey]),
        rewoundFingerprints: _readTexts(json[_rewoundKey]),
        nextSourceFingerprint: json[_nextSourceKey] as String?,
        lastSourceFingerprint: json[_lastSourceKey] as String?,
        historyFingerprints: _readTexts(json[_historyKey]),
      ),
      position: Duration(milliseconds: json[_positionKey] as int? ?? 0),
    );
  }

  List<String> _readTexts(Object? value) {
    if (value is! List) return const [];

    return List.unmodifiable(value.whereType<String>());
  }
}
