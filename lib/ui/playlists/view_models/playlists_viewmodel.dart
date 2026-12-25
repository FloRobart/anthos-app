import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/playlist_repository.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [PlaylistsViewModel].
final playlistsViewModelProvider = Provider<PlaylistsViewModel>((ref) {
  return PlaylistsViewModel(
    playlistRepository: ref.read(playlistRepositoryProvider),
  );
});

/// What the user does with its playlists.
class PlaylistsViewModel {
  const PlaylistsViewModel({required this.playlistRepository});

  final PlaylistRepository playlistRepository;

  /// Creates an empty playlist. Returns its id.
  String create(String name) => playlistRepository.createPlaylist(name);

  void rename(String playlistId, String name) {
    playlistRepository.renamePlaylist(playlistId, name);
  }

  void delete(String playlistId) =>
      playlistRepository.deletePlaylist(playlistId);

  /// Moves the track at [oldIndex] of [tracks] to [newIndex], the index it gets once moved.
  void moveTrack(
    String playlistId,
    List<Track> tracks,
    int oldIndex,
    int newIndex,
  ) {
    final reorderedTracks = [...tracks];
    final movedTrack = reorderedTracks.removeAt(oldIndex);
    reorderedTracks.insert(newIndex, movedTrack);

    playlistRepository.moveTrack(
      playlistId,
      movedTrack.fingerprint,
      previousFingerprint: newIndex > 0
          ? reorderedTracks[newIndex - 1].fingerprint
          : null,
      nextFingerprint: newIndex < reorderedTracks.length - 1
          ? reorderedTracks[newIndex + 1].fingerprint
          : null,
    );
  }
}
