import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/playable_library_reader.dart';
import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/data/services/audio/anthos_audio_handler.dart';
import 'package:anthos_app/data/services/audio/playback_controller.dart';
import 'package:anthos_app/data/services/audio/playback_engine.dart';
import 'package:anthos_app/data/services/audio/playback_session_storage.dart';
import 'package:anthos_app/data/services/audio/track_audio_sources.dart';
import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:anthos_app/data/services/sync/stream_token_service.dart';
import 'package:anthos_app/domain/playback/playback_queue.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [PlaybackController], which runs the playback for the whole application.
final playbackControllerProvider = Provider<PlaybackController>((ref) {
  final streamTokenService = ref.read(streamTokenServiceProvider);
  final settingsRepository = ref.read(settingsRepositoryProvider);

  final controller = PlaybackController(
    engine: PlaybackEngine(
      hasEqualizer: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
    ),
    queue: PlaybackQueue(),
    libraryStore: ref.read(libraryStoreProvider),
    libraryReader: ref.read(playableLibraryReaderProvider),
    audioSources: TrackAudioSources(
      streamTokenService: streamTokenService,
      deviceFiles: ref.read(deviceFilesProvider),
    ),
    streamTokenService: streamTokenService,
    trackRepository: ref.read(trackRepositoryProvider),
    sessionStorage: PlaybackSessionStorage(
      preferences: ref.read(sharedPreferencesProvider),
    ),
  );

  final settingsSubscription = settingsRepository.changes.listen(
    controller.applySettings,
  );
  ref.onDispose(() {
    settingsSubscription.cancel();
    controller.dispose();
  });

  return controller;
});

/// Provides the [AnthosAudioHandler], the playback as the system sees it.
final audioHandlerProvider = Provider<AnthosAudioHandler>((ref) {
  return AnthosAudioHandler(
    controller: ref.read(playbackControllerProvider),
    coverRepository: ref.read(coverRepositoryProvider),
    libraryReader: ref.read(playableLibraryReaderProvider),
    settingsRepository: ref.read(settingsRepositoryProvider),
  );
});
