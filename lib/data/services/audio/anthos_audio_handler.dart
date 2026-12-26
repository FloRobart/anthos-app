import 'dart:async';

import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/data/repositories/library/playable_library_reader.dart';
import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/data/services/audio/android_auto/android_auto_browser.dart';
import 'package:anthos_app/data/services/audio/android_auto/media_ids.dart';
import 'package:anthos_app/data/services/audio/android_auto/media_items.dart';
import 'package:anthos_app/data/services/audio/frequency_feedback.dart';
import 'package:anthos_app/data/services/audio/home_widget_updater.dart';
import 'package:anthos_app/data/services/audio/playback_controller.dart';
import 'package:anthos_app/data/services/audio/playback_controls.dart';
import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/utils/frequency_text.dart';
import 'package:anthos_app/utils/search_text.dart';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/* Jump of the buttons "forward" and "backward" of the headphones and of the cars */
const Duration _seekStep = Duration(seconds: 10);

/* Tracks given to a search of Android Auto */
const int _maximumSearchResults = 50;

/// The playback as the system sees it: the notification, the lock screen, the buttons of the
/// headphones, the widget of the home screen and Android Auto. Every command goes to the
/// [PlaybackController]; every change of the playback goes back to the system.
class AnthosAudioHandler extends BaseAudioHandler {
  AnthosAudioHandler({
    required this.controller,
    required this.coverRepository,
    required this.libraryReader,
    required this.settingsRepository,
  }) {
    _listenToPlayback();
  }

  final PlaybackController controller;
  final CoverRepository coverRepository;
  final PlayableLibraryReader libraryReader;
  final SettingsRepository settingsRepository;

  final AndroidAutoBrowser _androidAutoBrowser = const AndroidAutoBrowser();
  late final HomeWidgetUpdater _homeWidgetUpdater = HomeWidgetUpdater(
    coverRepository: coverRepository,
  );
  late final FrequencyFeedback _frequencyFeedback = FrequencyFeedback(
    onChanged: _publishFrequencyFeedback,
  );

  void _listenToPlayback() {
    final engine = controller.engine;

    engine.playbackEvents.listen((_) => _publishPlaybackState());
    engine.playingChanges.listen((_) {
      _publishPlaybackState();
      _updateHomeWidget();
    });
    engine.playbackEvents
        .map((event) => event.duration)
        .distinct()
        .listen(_publishRealDuration);
    controller.queueSnapshots.listen((_) {
      _publishPlaybackState();
      _updateHomeWidget();
      _prepareNextCover();
    });
    controller.currentTracks.listen(_publishCurrentTrack);
    unawaited(controller.ready.then((_) => _updateHomeWidget()));
  }

  /*==========================================================================*/
  /* Commands of the system                                                   */
  /*==========================================================================*/

  @override
  Future<void> play() => controller.play();

  @override
  Future<void> pause() => controller.pause();

  @override
  Future<void> stop() async {
    await controller.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) => controller.seek(position);

  @override
  Future<void> fastForward() {
    return controller.seek(controller.engine.position + _seekStep);
  }

  @override
  Future<void> rewind() {
    final position = controller.engine.position - _seekStep;
    return controller.seek(position < Duration.zero ? Duration.zero : position);
  }

  @override
  Future<void> skipToNext() => controller.skipToNext();

  @override
  Future<void> skipToPrevious() => controller.skipToPrevious();

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    controller.setShuffleEnabled(shuffleMode != AudioServiceShuffleMode.none);
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    controller.setRepeatMode(switch (repeatMode) {
      AudioServiceRepeatMode.one => PlaybackRepeatMode.one,
      AudioServiceRepeatMode.all ||
      AudioServiceRepeatMode.group => PlaybackRepeatMode.all,
      AudioServiceRepeatMode.none => PlaybackRepeatMode.off,
    });
  }

  /// The buttons of frequency of the notification and of the widget. A press on the widget may have
  /// just started the application: the current track is known once the library is read.
  @override
  Future<dynamic> customAction(
    String name, [
    Map<String, dynamic>? extras,
  ]) async {
    final levelChange = switch (name) {
      FrequencyActions.up => 1,
      FrequencyActions.down => -1,
      _ => 0,
    };
    if (levelChange == 0) return;

    await controller.ready;
    final fingerprint = controller.queueSnapshot.currentFingerprint;
    final track = fingerprint == null
        ? null
        : controller.changeFrequency(fingerprint, levelChange);
    if (track == null) return;

    _frequencyFeedback.show(
      action: name,
      text: describeNewFrequency(
        track.weightLevel,
        controller.probabilityOf(track),
      ),
    );
  }

  /// The application leaves the recent apps: a paused playback leaves with it.
  @override
  Future<void> onTaskRemoved() async {
    if (!controller.engine.isPlaying) await stop();
  }

  /*==========================================================================*/
  /* Android Auto                                                             */
  /*==========================================================================*/

  @override
  Future<List<MediaItem>> getChildren(
    String parentMediaId, [
    Map<String, dynamic>? options,
  ]) async {
    await controller.ready;

    if (parentMediaId == AudioService.recentRootId) {
      return [?mediaItem.value];
    }

    return _androidAutoBrowser.getChildren(
      parentMediaId,
      libraryReader.current,
      librarySort: settingsRepository.settings.trackSort,
    );
  }

  @override
  Future<void> playFromMediaId(
    String mediaId, [
    Map<String, dynamic>? extras,
  ]) async {
    switch (MediaIds.parse(mediaId)) {
      case ShuffleMediaId(:final source):
        await controller.playSource(source, isShuffleEnabled: true);
      case TrackMediaId(:final source, :final fingerprint):
        await controller.playSource(source, firstFingerprint: fingerprint);
      case FolderMediaId() || SourceMediaId() || null:
        return;
    }
  }

  /// A search by voice: a playlist of this name at random, or else the first track found.
  @override
  Future<void> playFromSearch(
    String query, [
    Map<String, dynamic>? extras,
  ]) async {
    await controller.ready;
    final library = libraryReader.current;
    final normalizedQuery = normalizeSearchText(query);

    final playlist = library.playlists
        .where(
          (playlist) => normalizeSearchText(playlist.name) == normalizedQuery,
        )
        .firstOrNull;
    if (playlist != null) {
      await controller.playSource(
        PlaybackSource.playlist(playlist.id),
        isShuffleEnabled: true,
      );
      return;
    }

    final firstTrack = _searchTracks(query).firstOrNull;
    await controller.playSource(
      const PlaybackSource.library(),
      firstFingerprint: firstTrack?.fingerprint,
      isShuffleEnabled: true,
    );
  }

  @override
  Future<List<MediaItem>> search(
    String query, [
    Map<String, dynamic>? extras,
  ]) async {
    await controller.ready;

    return [
      for (final track in _searchTracks(query).take(_maximumSearchResults))
        buildTrackMediaItem(track, source: const PlaybackSource.library()),
    ];
  }

  List<Track> _searchTracks(String query) {
    if (query.trim().isEmpty) return const [];

    return libraryReader.current.searchTracks(
      query,
      settingsRepository.settings.trackSort,
    );
  }

  /*==========================================================================*/
  /* State of the playback                                                    */
  /*==========================================================================*/

  void _publishPlaybackState() {
    final engine = controller.engine;
    final queue = controller.queueSnapshot;

    playbackState.add(
      playbackState.value.copyWith(
        controls: PlaybackControls.build(
          isPlaying: engine.isPlaying,
          litAction: _frequencyFeedback.litAction,
        ),
        androidCompactActionIndices: PlaybackControls.compactIndices,
        systemActions: PlaybackControls.systemActions,
        processingState: _mapProcessingState(engine.processingState),
        playing: engine.isPlaying,
        updatePosition: engine.position,
        bufferedPosition: engine.bufferedPosition,
        speed: 1,
        shuffleMode: queue.isShuffleEnabled
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
        repeatMode: switch (queue.repeatMode) {
          PlaybackRepeatMode.off => AudioServiceRepeatMode.none,
          PlaybackRepeatMode.all => AudioServiceRepeatMode.all,
          PlaybackRepeatMode.one => AudioServiceRepeatMode.one,
        },
      ),
    );
  }

  AudioProcessingState _mapProcessingState(ProcessingState processingState) {
    return switch (processingState) {
      ProcessingState.idle => AudioProcessingState.idle,
      ProcessingState.loading => AudioProcessingState.loading,
      ProcessingState.buffering => AudioProcessingState.buffering,
      ProcessingState.ready => AudioProcessingState.ready,
      ProcessingState.completed => AudioProcessingState.completed,
    };
  }

  /// Shows the current track. Its cover follows once read: the track shows without waiting for it.
  Future<void> _publishCurrentTrack(Track? track) async {
    _updateHomeWidget();
    if (track == null) {
      mediaItem.add(null);
      return;
    }

    final previousItem = mediaItem.value;
    final isSameTrack =
        previousItem?.extras?[fingerprintExtraKey] == track.fingerprint;
    final newItem = buildTrackMediaItem(
      track,
      source: controller.queueSnapshot.source,
      artUri: isSameTrack ? previousItem?.artUri : null,
    );
    if (isSameTrack && _showsSameTexts(previousItem!, newItem)) return;

    if (isSameTrack) {
      mediaItem.add(newItem.copyWith(duration: previousItem!.duration));
      return;
    }

    mediaItem.add(newItem);
    _frequencyFeedback.cancel();
    _publishPlaybackState();

    final canStream = libraryReader.current.canStream;
    unawaited(_homeWidgetUpdater.showCover(track, canStream: canStream));
    final artUri = await coverRepository.buildArtUri(
      track,
      canStream: canStream,
    );
    final currentItem = mediaItem.value;
    final isStillCurrentTrack = currentItem?.id == newItem.id;
    if (artUri == null || currentItem == null || !isStillCurrentTrack) return;

    mediaItem.add(currentItem.copyWith(artUri: artUri));
  }

  bool _showsSameTexts(MediaItem previousItem, MediaItem newItem) {
    return previousItem.id == newItem.id &&
        previousItem.title == newItem.title &&
        previousItem.artist == newItem.artist &&
        previousItem.album == newItem.album;
  }

  /// The player knows the real length of the track, often more precise than the one of its tags.
  void _publishRealDuration(Duration? duration) {
    final currentItem = mediaItem.value;
    if (duration == null || currentItem == null) return;

    final currentFingerprint = controller.engine.currentFingerprint;
    final isCurrentTrack =
        currentItem.extras?[fingerprintExtraKey] == currentFingerprint;
    if (!isCurrentTrack || currentItem.duration == duration) return;

    mediaItem.add(currentItem.copyWith(duration: duration));
  }

  /// Shows the new frequency instead of the title of the track, or the title again. The title
  /// itself does not change: a car or a watch reads it too.
  void _publishFrequencyFeedback() {
    final currentItem = mediaItem.value;
    if (currentItem == null) return;

    final text = _frequencyFeedback.text;
    mediaItem.add(
      currentItem.copyWith(
        displayTitle: text,
        displaySubtitle: text == null ? null : currentItem.artist,
      ),
    );
    _publishPlaybackState();
  }

  void _prepareNextCover() {
    final nextTrack = controller.nextTrack;
    if (nextTrack == null) return;

    _homeWidgetUpdater.prepareCover(
      nextTrack,
      canStream: libraryReader.current.canStream,
    );
  }

  /// Shows the playback on the widget. Until the last playback is taken back, the widget keeps what
  /// it shows: it would otherwise go blank for a moment each time a press starts the application.
  void _updateHomeWidget() {
    if (!controller.isReady) return;

    final track = controller.currentTrack;
    _homeWidgetUpdater.update(
      track: track,
      isPlaying: controller.engine.isPlaying,
      hasPrevious: controller.hasPrevious,
      probability: track == null ? null : controller.probabilityOf(track),
    );
  }
}
