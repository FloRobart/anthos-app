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

/// What the user can do with one or several tracks, from any screen.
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
    controller.playNext(_fingerprintsOf(tracks));
  }

  void addToUpNext(List<Track> tracks) {
    controller.addToUpNext(_fingerprintsOf(tracks));
  }

  void setFavorite(List<Track> tracks, {required bool isFavorite}) {
    playlistRepository.setFavorite(
      _fingerprintsOf(tracks),
      isFavorite: isFavorite,
    );
  }

  /// Changes the frequency of a track by [levelChange] levels. Returns the track changed.
  Track? changeFrequency(Track track, int levelChange) {
    return controller.changeFrequency(track.fingerprint, levelChange);
  }

  /// Changes the frequency of several tracks by [levelChange] levels each.
  void changeFrequencies(List<Track> tracks, int levelChange) {
    controller.changeFrequencies(_fingerprintsOf(tracks), levelChange);
  }

  void addToPlaylist(String playlistId, List<Track> tracks) {
    playlistRepository.addTracks(playlistId, _fingerprintsOf(tracks));
  }

  void removeFromPlaylist(String playlistId, List<Track> tracks) {
    playlistRepository.removeTracks(playlistId, _fingerprintsOf(tracks));
  }

  /// Hides tracks on every device, or shows them again.
  void setHidden(List<Track> tracks, {required bool isHidden}) {
    trackRepository.setHidden(_fingerprintsOf(tracks), isHidden: isHidden);
  }

  List<String> _fingerprintsOf(List<Track> tracks) {
    return [for (final track in tracks) track.fingerprint];
  }
}
