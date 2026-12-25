import 'package:anthos_app/data/models/sync/json_fields.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';

/// The changes of this device the server has not received yet, as they were when they were read:
/// a row changed again while they are sent stays to send.
class LocalChanges {
  const LocalChanges({
    required this.tracks,
    required this.playlists,
    required this.playlistEntries,
  });

  final List<Track> tracks;
  final List<Playlist> playlists;
  final List<PlaylistEntry> playlistEntries;

  bool get isEmpty =>
      tracks.isEmpty && playlists.isEmpty && playlistEntries.isEmpty;

  /// The body of the request that sends them.
  Map<String, Object?> toJson() {
    return {
      'tracks': [for (final track in tracks) _trackToJson(track)],
      'playlists': [
        for (final playlist in playlists) _playlistToJson(playlist),
      ],
      'playlist_entries': [
        for (final entry in playlistEntries) _playlistEntryToJson(entry),
      ],
    };
  }

  /* The frequency and the hiding are sent with the time of their change, only once the user
     changed them: the server keeps the latest change of every device */
  Map<String, Object?> _trackToJson(Track track) {
    final weightChangedAt = track.weightChangedAt;
    final lastPlayedAt = track.lastPlayedAt;
    final deletionChangedAt = track.deletionChangedAt;

    return {
      'fingerprint': track.fingerprint,
      'title': track.title,
      'artist': track.artist,
      'album': track.album,
      'album_artist': track.albumArtist,
      'genre': track.genre,
      'release_year': track.releaseYear,
      'track_number': track.trackNumber,
      'disc_number': track.discNumber,
      'duration_ms': track.duration.inMilliseconds,
      'file_size': track.fileSize,
      'file_extension': track.fileExtension,
      'play_count_delta': track.pendingPlayCount,
      if (weightChangedAt != null) 'weight_level': track.weightLevel,
      if (weightChangedAt != null)
        'weight_changed_at': writeDate(weightChangedAt),
      if (lastPlayedAt != null) 'last_played_at': writeDate(lastPlayedAt),
      if (deletionChangedAt != null) 'is_deleted': track.isDeleted,
      if (deletionChangedAt != null)
        'deletion_changed_at': writeDate(deletionChangedAt),
    };
  }

  Map<String, Object?> _playlistToJson(Playlist playlist) {
    return {
      'id': playlist.id,
      'name': playlist.name,
      'modified_at': writeDate(playlist.modifiedAt),
      'is_deleted': playlist.isDeleted,
    };
  }

  Map<String, Object?> _playlistEntryToJson(PlaylistEntry entry) {
    return {
      'playlist_id': entry.playlistId,
      'track_fingerprint': entry.trackFingerprint,
      'sort_position': entry.sortPosition,
      'modified_at': writeDate(entry.modifiedAt),
      'is_deleted': entry.isDeleted,
    };
  }
}
