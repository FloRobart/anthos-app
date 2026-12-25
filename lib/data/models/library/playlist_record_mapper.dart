import 'package:anthos_app/data/models/library/record_fields.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';

/// Writes a playlist as a record of the database.
Map<String, Object?> playlistToRecord(Playlist playlist) {
  return {
    'name': playlist.name,
    'isFavorites': playlist.isFavorites,
    'modifiedAt': writeDate(playlist.modifiedAt),
    'isDeleted': playlist.isDeleted,
    'localRevision': playlist.localRevision,
  };
}

/// Reads a playlist written by [playlistToRecord].
Playlist playlistFromRecord(String id, Map<String, Object?> record) {
  return Playlist(
    id: id,
    name: readString(record, 'name') ?? '',
    isFavorites: readBool(record, 'isFavorites'),
    modifiedAt:
        readDate(record, 'modifiedAt') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    isDeleted: readBool(record, 'isDeleted'),
    localRevision: readInt(record, 'localRevision') ?? 0,
  );
}

/// Writes a track of a playlist as a record of the database.
Map<String, Object?> playlistEntryToRecord(PlaylistEntry entry) {
  return {
    'playlistId': entry.playlistId,
    'trackFingerprint': entry.trackFingerprint,
    'sortPosition': entry.sortPosition,
    'modifiedAt': writeDate(entry.modifiedAt),
    'isDeleted': entry.isDeleted,
    'localRevision': entry.localRevision,
  };
}

/// Reads a track of a playlist written by [playlistEntryToRecord], null when it is unreadable.
PlaylistEntry? playlistEntryFromRecord(Map<String, Object?> record) {
  final playlistId = readString(record, 'playlistId');
  final trackFingerprint = readString(record, 'trackFingerprint');
  if (playlistId == null || trackFingerprint == null) return null;

  return PlaylistEntry(
    playlistId: playlistId,
    trackFingerprint: trackFingerprint,
    sortPosition: readDouble(record, 'sortPosition') ?? 0,
    modifiedAt:
        readDate(record, 'modifiedAt') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    isDeleted: readBool(record, 'isDeleted'),
    localRevision: readInt(record, 'localRevision') ?? 0,
  );
}
