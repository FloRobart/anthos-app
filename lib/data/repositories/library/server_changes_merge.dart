import 'package:anthos_app/data/models/sync/server_rows.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';

/* How a row of the server joins the row of this device: for each change, the latest one wins,
   wherever it was made. A change of this device the server has not received yet stays, unless
   the server holds a later one */

/// The track of this device once [serverTrack] is received. [localTrack] is null for a track
/// this device does not know yet.
Track mergeServerTrack(
  Track? localTrack,
  ServerTrack serverTrack, {
  required DateTime receivedAt,
}) {
  if (localTrack == null) return _buildTrackFromServer(serverTrack, receivedAt);

  final isServerWeightLater = isLaterChange(
    serverTrack.weightChangedAt,
    localTrack.weightChangedAt,
  );
  final isServerDeletionLater = isLaterChange(
    serverTrack.deletionChangedAt,
    localTrack.deletionChangedAt,
  );

  /* The file of this device is the reference for its own tags */
  final trackWithTags = localTrack.isStoredOnDevice
      ? localTrack
      : _copyServerTags(localTrack, serverTrack);

  return trackWithTags.copyWith(
    weightLevel: isServerWeightLater
        ? serverTrack.weightLevel
        : localTrack.weightLevel,
    weightChangedAt: isServerWeightLater
        ? serverTrack.weightChangedAt
        : localTrack.weightChangedAt,
    isDeleted: isServerDeletionLater
        ? serverTrack.isDeleted
        : localTrack.isDeleted,
    deletionChangedAt: isServerDeletionLater
        ? serverTrack.deletionChangedAt
        : localTrack.deletionChangedAt,
    syncedPlayCount: serverTrack.playCount,
    lastPlayedAt: _latestDate(
      localTrack.lastPlayedAt,
      serverTrack.lastPlayedAt,
    ),
    isUploaded: serverTrack.isUploaded,
    hasServerCover: serverTrack.hasCover,
    isKnownByServer: true,
  );
}

/// The playlist of this device once [serverPlaylist] is received.
Playlist mergeServerPlaylist(
  Playlist? localPlaylist,
  ServerPlaylist serverPlaylist,
) {
  if (localPlaylist != null &&
      !serverPlaylist.modifiedAt.isAfter(localPlaylist.modifiedAt)) {
    return localPlaylist.copyWith(isFavorites: serverPlaylist.isFavorites);
  }

  return Playlist(
    id: serverPlaylist.id,
    name: serverPlaylist.name,
    isFavorites: serverPlaylist.isFavorites,
    modifiedAt: serverPlaylist.modifiedAt,
    isDeleted: serverPlaylist.isDeleted,
  );
}

/// The track of a playlist of this device once [serverEntry] is received.
PlaylistEntry mergeServerPlaylistEntry(
  PlaylistEntry? localEntry,
  ServerPlaylistEntry serverEntry,
) {
  if (localEntry != null &&
      !serverEntry.modifiedAt.isAfter(localEntry.modifiedAt)) {
    return localEntry;
  }

  return PlaylistEntry(
    playlistId: serverEntry.playlistId,
    trackFingerprint: serverEntry.trackFingerprint,
    sortPosition: serverEntry.sortPosition,
    modifiedAt: serverEntry.modifiedAt,
    isDeleted: serverEntry.isDeleted,
  );
}

/// Whether [serverTime] comes after [localTime]: a change this device has never seen.
bool isLaterChange(DateTime? serverTime, DateTime? localTime) {
  if (serverTime == null) return false;

  return localTime == null || serverTime.isAfter(localTime);
}

Track _buildTrackFromServer(ServerTrack serverTrack, DateTime receivedAt) {
  return Track(
    fingerprint: serverTrack.fingerprint,
    title: serverTrack.title,
    artist: serverTrack.artist,
    album: serverTrack.album,
    albumArtist: serverTrack.albumArtist,
    genre: serverTrack.genre,
    releaseYear: serverTrack.releaseYear,
    trackNumber: serverTrack.trackNumber,
    discNumber: serverTrack.discNumber,
    duration: serverTrack.duration,
    fileSize: serverTrack.fileSize,
    fileExtension: serverTrack.fileExtension,
    weightLevel: serverTrack.weightLevel,
    weightChangedAt: serverTrack.weightChangedAt,
    syncedPlayCount: serverTrack.playCount,
    lastPlayedAt: serverTrack.lastPlayedAt,
    isDeleted: serverTrack.isDeleted,
    deletionChangedAt: serverTrack.deletionChangedAt,
    isUploaded: serverTrack.isUploaded,
    hasServerCover: serverTrack.hasCover,
    isKnownByServer: true,
    addedAt: receivedAt,
  );
}

Track _copyServerTags(Track localTrack, ServerTrack serverTrack) {
  return localTrack.copyWith(
    title: serverTrack.title,
    artist: serverTrack.artist,
    album: serverTrack.album,
    albumArtist: serverTrack.albumArtist,
    genre: serverTrack.genre,
    releaseYear: serverTrack.releaseYear,
    trackNumber: serverTrack.trackNumber,
    discNumber: serverTrack.discNumber,
    duration: serverTrack.duration,
    fileSize: serverTrack.fileSize,
    fileExtension: serverTrack.fileExtension,
  );
}

DateTime? _latestDate(DateTime? first, DateTime? second) {
  if (first == null) return second;
  if (second == null) return first;

  return second.isAfter(first) ? second : first;
}
