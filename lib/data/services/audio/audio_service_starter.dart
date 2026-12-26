import 'dart:ui';

import 'package:anthos_app/data/services/audio/anthos_audio_handler.dart';
import 'package:anthos_app/data/services/audio/ordered_audio_service_platform.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_service_platform_interface/audio_service_platform_interface.dart';
import 'package:flutter/foundation.dart';

/* Android Auto shows the folders and the tracks as lists, and offers its search */
const Map<String, dynamic> _androidAutoRootExtras = {
  'android.media.browse.CONTENT_STYLE_SUPPORTED': true,
  'android.media.browse.CONTENT_STYLE_BROWSABLE_HINT': 1,
  'android.media.browse.CONTENT_STYLE_PLAYABLE_HINT': 1,
  'android.media.browse.SEARCH_SUPPORTED': true,
};

/// Registers the playback with the system: the notification, the lock screen and Android Auto on
/// Android, the media keys on the web. The computers play without it.
Future<void> startAudioService(AnthosAudioHandler handler) async {
  final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final hasSystemPlayback = kIsWeb || isAndroid;
  if (!hasSystemPlayback) return;

  if (isAndroid) AudioServicePlatform.instance = OrderedAudioServicePlatform();
  try {
    await AudioService.init(
      builder: () => handler,
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'fr.florobart.anthos.playback',
        androidNotificationChannelName: 'Lecture',
        androidNotificationChannelDescription: 'La musique en cours de lecture',
        androidNotificationIcon: 'drawable/ic_notification',
        notificationColor: Color(0xFF120B24),

        /* The notification stays while paused, so that the playback can start again from it: the
           playback stops by itself after a long pause */
        androidStopForegroundOnPause: false,
        androidBrowsableRootExtras: _androidAutoRootExtras,
      ),
    );
  } catch (error, stackTrace) {
    debugPrint('Failed to start the audio service: $error\n$stackTrace');
  }
}
