import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';

/// The library at one moment: every track, playlist and track of playlist known on this device,
/// the hidden and deleted ones included. Never changed: the repository replaces it at each change.
class LibrarySnapshot {
  const LibrarySnapshot({
    required this.isLoaded,
    required this.tracksByFingerprint,
    required this.playlistsById,
    required this.entriesByPlaylistId,
  });

  /// The library while it is read from the storage of the device, at the start.
  const LibrarySnapshot.loading()
    : isLoaded = false,
      tracksByFingerprint = const {},
      playlistsById = const {},
      entriesByPlaylistId = const {};

  final bool isLoaded;
  final Map<String, Track> tracksByFingerprint;
  final Map<String, Playlist> playlistsById;

  /// The entries of each playlist, by the fingerprint of their track.
  final Map<String, Map<String, PlaylistEntry>> entriesByPlaylistId;
}
