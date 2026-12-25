import 'package:anthos_app/data/models/sync/json_fields.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';

/// A track as anthos-api gives it.
class ServerTrack {
  const ServerTrack({
    required this.fingerprint,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumArtist,
    required this.genre,
    required this.releaseYear,
    required this.trackNumber,
    required this.discNumber,
    required this.duration,
    required this.fileSize,
    required this.fileExtension,
    required this.isUploaded,
    required this.hasCover,
    required this.weightLevel,
    required this.weightChangedAt,
    required this.playCount,
    required this.lastPlayedAt,
    required this.isDeleted,
    required this.deletionChangedAt,
  });

  factory ServerTrack.fromJson(Map<String, dynamic> json) {
    return ServerTrack(
      fingerprint: readRequiredString(json, 'fingerprint'),
      title: readRequiredString(json, 'title'),
      artist: readOptionalString(json, 'artist'),
      album: readOptionalString(json, 'album'),
      albumArtist: readOptionalString(json, 'album_artist'),
      genre: readOptionalString(json, 'genre'),
      releaseYear: readOptionalInt(json, 'release_year'),
      trackNumber: readOptionalInt(json, 'track_number'),
      discNumber: readOptionalInt(json, 'disc_number'),
      duration: Duration(milliseconds: readRequiredInt(json, 'duration_ms')),
      fileSize: readRequiredInt(json, 'file_size'),
      fileExtension: readRequiredString(json, 'file_extension'),
      isUploaded: readRequiredBool(json, 'is_uploaded'),
      hasCover: readRequiredBool(json, 'has_cover'),
      weightLevel: WeightLevel.clamp(readRequiredInt(json, 'weight_level')),
      weightChangedAt: readOptionalDate(json, 'weight_changed_at'),
      playCount: readRequiredInt(json, 'play_count'),
      lastPlayedAt: readOptionalDate(json, 'last_played_at'),
      isDeleted: readRequiredBool(json, 'is_deleted'),
      deletionChangedAt: readOptionalDate(json, 'deletion_changed_at'),
    );
  }

  final String fingerprint;
  final String title;
  final String? artist;
  final String? album;
  final String? albumArtist;
  final String? genre;
  final int? releaseYear;
  final int? trackNumber;
  final int? discNumber;
  final Duration duration;
  final int fileSize;
  final String fileExtension;
  final bool isUploaded;
  final bool hasCover;
  final int weightLevel;
  final DateTime? weightChangedAt;
  final int playCount;
  final DateTime? lastPlayedAt;
  final bool isDeleted;
  final DateTime? deletionChangedAt;
}

/// A playlist as anthos-api gives it.
class ServerPlaylist {
  const ServerPlaylist({
    required this.id,
    required this.name,
    required this.isFavorites,
    required this.modifiedAt,
    required this.isDeleted,
  });

  factory ServerPlaylist.fromJson(Map<String, dynamic> json) {
    return ServerPlaylist(
      id: readRequiredString(json, 'id'),
      name: readRequiredString(json, 'name'),
      isFavorites: readRequiredBool(json, 'is_favorites'),
      modifiedAt: readRequiredDate(json, 'modified_at'),
      isDeleted: readRequiredBool(json, 'is_deleted'),
    );
  }

  final String id;
  final String name;
  final bool isFavorites;
  final DateTime modifiedAt;
  final bool isDeleted;
}

/// A track of a playlist as anthos-api gives it.
class ServerPlaylistEntry {
  const ServerPlaylistEntry({
    required this.playlistId,
    required this.trackFingerprint,
    required this.sortPosition,
    required this.modifiedAt,
    required this.isDeleted,
  });

  factory ServerPlaylistEntry.fromJson(Map<String, dynamic> json) {
    return ServerPlaylistEntry(
      playlistId: readRequiredString(json, 'playlist_id'),
      trackFingerprint: readRequiredString(json, 'track_fingerprint'),
      sortPosition: readRequiredDouble(json, 'sort_position'),
      modifiedAt: readRequiredDate(json, 'modified_at'),
      isDeleted: readRequiredBool(json, 'is_deleted'),
    );
  }

  final String playlistId;
  final String trackFingerprint;
  final double sortPosition;
  final DateTime modifiedAt;
  final bool isDeleted;
}

/// A page of the changes of the server, since the last version this device received.
class ServerChangesPage {
  const ServerChangesPage({
    required this.tracks,
    required this.playlists,
    required this.playlistEntries,
    required this.cursor,
    required this.hasMore,
  });

  factory ServerChangesPage.fromJson(Map<String, dynamic> json) {
    return ServerChangesPage(
      tracks: readObjectList(json, 'tracks').map(ServerTrack.fromJson).toList(),
      playlists: readObjectList(
        json,
        'playlists',
      ).map(ServerPlaylist.fromJson).toList(),
      playlistEntries: readObjectList(
        json,
        'playlist_entries',
      ).map(ServerPlaylistEntry.fromJson).toList(),
      cursor: readRequiredInt(json, 'cursor'),
      hasMore: readRequiredBool(json, 'has_more'),
    );
  }

  final List<ServerTrack> tracks;
  final List<ServerPlaylist> playlists;
  final List<ServerPlaylistEntry> playlistEntries;

  /// The version to give back as "since", for the next page.
  final int cursor;
  final bool hasMore;
}
