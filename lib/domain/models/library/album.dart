import 'package:anthos_app/domain/models/tracks/track.dart';

/// An album of the library: the tracks with the same album and the same album artist.
class Album {
  const Album({
    required this.key,
    required this.title,
    required this.artist,
    required this.releaseYear,
    required this.tracks,
  });

  /// Identifies the album in the library and in the addresses of the application.
  final String key;
  final String title;
  final String? artist;
  final int? releaseYear;

  /// The tracks, in the order of the album: disc, then number.
  final List<Track> tracks;

  /// The track whose cover stands for the album.
  Track get coverTrack => tracks.first;
}
