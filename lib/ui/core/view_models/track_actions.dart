import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/playlist_repository.dart';
import 'package:anthos_app/data/repositories/library/track_repository.dart';
import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/data/services/audio/playback_controller.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [TrackActions].
final trackActionsProvider = Provider<TrackActions>((ref) {
  return TrackActions(
    controller: ref.read(playbackControllerProvider),
    trackRepository: ref.read(trackRepositoryProvider),
    playlistRepository: ref.read(playlistRepositoryProvider),
  );
});

/// What the user can do with a track, from any screen.
class TrackActions {
  const TrackActions({
    required this.controller,
    required this.trackRepository,
    required this.playlistRepository,
  });

  final PlaybackController controller;
  final TrackRepository trackRepository;
  final PlaylistRepository playlistRepository;

  /// Plays [track], then the rest of [source].
  Future<void> play(Track track, PlaybackSource source) {
    return controller.playSource(source, firstFingerprint: track.fingerprint);
  }

  /// Plays the tracks of [source], at random or in order.
  Future<void> playSource(
    PlaybackSource source, {
    required bool isShuffleEnabled,
  }) {
    return controller.playSource(source, isShuffleEnabled: isShuffleEnabled);
  }

  void playNext(List<Track> tracks) {
    controller.playNext([for (final track in tracks) track.fingerprint]);
  }

  void addToUpNext(List<Track> tracks) {
    controller.addToUpNext([for (final track in tracks) track.fingerprint]);
  }

  void setFavorite(Track track, {required bool isFavorite}) {
    playlistRepository.setFavorite(track.fingerprint, isFavorite: isFavorite);
  }

  /// Changes the frequency of a track by [levelChange] levels. Returns the track changed.
  Track? changeFrequency(Track track, int levelChange) {
    return controller.changeFrequency(track.fingerprint, levelChange);
  }

  void addToPlaylist(String playlistId, List<Track> tracks) {
    playlistRepository.addTracks(playlistId, [
      for (final track in tracks) track.fingerprint,
    ]);
  }

  void removeFromPlaylist(String playlistId, Track track) {
    playlistRepository.removeTrack(playlistId, track.fingerprint);
  }

  /// Hides a track on every device, or shows it again.
  void setHidden(Track track, {required bool isHidden}) {
    trackRepository.setHidden(track.fingerprint, isHidden: isHidden);
  }
}
