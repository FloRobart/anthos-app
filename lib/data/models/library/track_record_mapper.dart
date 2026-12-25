import 'package:anthos_app/data/models/library/record_fields.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';

/* The local path of a track is not written: it comes from the local files, read with it */

/// Writes a track as a record of the database.
Map<String, Object?> trackToRecord(Track track) {
  return {
    'title': track.title,
    'artist': track.artist,
    'album': track.album,
    'albumArtist': track.albumArtist,
    'genre': track.genre,
    'releaseYear': track.releaseYear,
    'trackNumber': track.trackNumber,
    'discNumber': track.discNumber,
    'durationMilliseconds': track.duration.inMilliseconds,
    'fileSize': track.fileSize,
    'fileExtension': track.fileExtension,
    'weightLevel': track.weightLevel,
    'weightChangedAt': writeDate(track.weightChangedAt),
    'syncedPlayCount': track.syncedPlayCount,
    'pendingPlayCount': track.pendingPlayCount,
    'lastPlayedAt': writeDate(track.lastPlayedAt),
    'isDeleted': track.isDeleted,
    'deletionChangedAt': writeDate(track.deletionChangedAt),
    'isUploaded': track.isUploaded,
    'hasServerCover': track.hasServerCover,
    'isKnownByServer': track.isKnownByServer,
    'localRevision': track.localRevision,
    'addedAt': writeDate(track.addedAt),
  };
}

/// Reads a track written by [trackToRecord].
Track trackFromRecord(String fingerprint, Map<String, Object?> record) {
  return Track(
    fingerprint: fingerprint,
    title: readString(record, 'title') ?? '',
    artist: readString(record, 'artist'),
    album: readString(record, 'album'),
    albumArtist: readString(record, 'albumArtist'),
    genre: readString(record, 'genre'),
    releaseYear: readInt(record, 'releaseYear'),
    trackNumber: readInt(record, 'trackNumber'),
    discNumber: readInt(record, 'discNumber'),
    duration: Duration(
      milliseconds: readInt(record, 'durationMilliseconds') ?? 0,
    ),
    fileSize: readInt(record, 'fileSize') ?? 0,
    fileExtension: readString(record, 'fileExtension') ?? '',
    weightLevel: WeightLevel.clamp(readInt(record, 'weightLevel') ?? 0),
    weightChangedAt: readDate(record, 'weightChangedAt'),
    syncedPlayCount: readInt(record, 'syncedPlayCount') ?? 0,
    pendingPlayCount: readInt(record, 'pendingPlayCount') ?? 0,
    lastPlayedAt: readDate(record, 'lastPlayedAt'),
    isDeleted: readBool(record, 'isDeleted'),
    deletionChangedAt: readDate(record, 'deletionChangedAt'),
    isUploaded: readBool(record, 'isUploaded'),
    hasServerCover: readBool(record, 'hasServerCover'),
    isKnownByServer: readBool(record, 'isKnownByServer'),
    localRevision: readInt(record, 'localRevision') ?? 0,
    addedAt: readDate(record, 'addedAt') ?? DateTime.now().toUtc(),
  );
}
