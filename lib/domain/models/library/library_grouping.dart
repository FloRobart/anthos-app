import 'package:anthos_app/domain/models/library/album.dart';
import 'package:anthos_app/domain/models/library/artist.dart';
import 'package:anthos_app/domain/models/library/track_ordering.dart';
import 'package:anthos_app/domain/models/library/track_texts.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';

/// Groups the tracks that have an album by album, sorted by title.
List<Album> buildAlbums(Iterable<Track> tracks) {
  final tracksByAlbumKey = <String, List<Track>>{};

  for (final track in tracks) {
    if (track.album == null) continue;

    tracksByAlbumKey.putIfAbsent(buildAlbumKey(track), () => []).add(track);
  }

  final albums = [
    for (final entry in tracksByAlbumKey.entries)
      _buildAlbum(entry.key, entry.value..sort(compareInAlbum)),
  ];

  return albums..sort(
    (first, second) => compareTexts(
      TrackTexts.of(first.coverTrack).album,
      TrackTexts.of(second.coverTrack).album,
    ),
  );
}

/// Groups the tracks by artist, sorted by name, the tracks without artist last.
List<Artist> buildArtists(Iterable<Track> tracks) {
  final tracksByArtistKey = <String, List<Track>>{};

  for (final track in tracks) {
    tracksByArtistKey.putIfAbsent(buildArtistKey(track), () => []).add(track);
  }

  final artists = [
    for (final entry in tracksByArtistKey.entries)
      _buildArtist(entry.key, entry.value..sort(compareByAlbum)),
  ];

  return artists..sort((first, second) => compareTexts(first.key, second.key));
}

/// The key of the album of [track]: the same album title and album artist, whatever their case
/// and their accents.
String buildAlbumKey(Track track) {
  final texts = TrackTexts.of(track);
  return '${texts.albumArtist}\n${texts.album}';
}

/// The key of the artist of [track], empty when it has none.
String buildArtistKey(Track track) => TrackTexts.of(track).artist;

Album _buildAlbum(String key, List<Track> tracks) {
  final firstTrack = tracks.first;

  return Album(
    key: key,
    title: firstTrack.album ?? '',
    artist: firstTrack.albumArtistOrArtist,
    releaseYear: firstTrack.releaseYear,
    tracks: List.unmodifiable(tracks),
  );
}

Artist _buildArtist(String key, List<Track> tracks) {
  final albumKeys = {
    for (final track in tracks)
      if (track.album != null) buildAlbumKey(track),
  };

  return Artist(
    key: key,
    name: tracks.first.artist ?? tracks.first.albumArtist,
    albumCount: albumKeys.length,
    tracks: List.unmodifiable(tracks),
  );
}
