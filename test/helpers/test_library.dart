import 'package:anthos_app/domain/models/library/library_snapshot.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';

/// A date far enough in the past for every test.
final DateTime testDate = DateTime.utc(2026, 1, 1);

/// A track stored on the device, with the tags the tests need.
Track buildTestTrack(
  String fingerprint, {
  String? title,
  String? artist,
  String? album,
  int? trackNumber,
  int weightLevel = 0,
  String? localPath = '/music/track.mp3',
  bool isUploaded = false,
  bool isDeleted = false,
}) {
  return Track(
    fingerprint: fingerprint,
    title: title ?? 'Titre $fingerprint',
    artist: artist,
    album: album,
    trackNumber: trackNumber,
    duration: const Duration(minutes: 3),
    fileSize: 1000,
    fileExtension: 'mp3',
    localPath: localPath,
    weightLevel: weightLevel,
    isUploaded: isUploaded,
    isDeleted: isDeleted,
    addedAt: testDate,
  );
}

/// A loaded library holding [tracks], and the playlists given with their tracks in order.
PlayableLibrary buildTestLibrary(
  List<Track> tracks, {
  Map<Playlist, List<String>> playlists = const {},
  bool canStream = false,
}) {
  return PlayableLibrary(
    canStream: canStream,
    snapshot: LibrarySnapshot(
      isLoaded: true,
      tracksByFingerprint: {
        for (final track in tracks) track.fingerprint: track,
      },
      playlistsById: {
        for (final playlist in playlists.keys) playlist.id: playlist,
      },
      entriesByPlaylistId: {
        for (final MapEntry(key: playlist, value: fingerprints)
            in playlists.entries)
          playlist.id: {
            for (var index = 0; index < fingerprints.length; index++)
              fingerprints[index]: PlaylistEntry(
                playlistId: playlist.id,
                trackFingerprint: fingerprints[index],
                sortPosition: index.toDouble(),
                modifiedAt: testDate,
              ),
          },
      },
    ),
  );
}
