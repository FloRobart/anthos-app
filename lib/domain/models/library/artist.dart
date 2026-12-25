import 'package:anthos_app/domain/models/tracks/track.dart';

/// An artist of the library, with its tracks.
class Artist {
  const Artist({
    required this.key,
    required this.name,
    required this.albumCount,
    required this.tracks,
  });

  /// Identifies the artist in the library and in the addresses of the application.
  final String key;

  /// Null for the tracks without any artist.
  final String? name;
  final int albumCount;

  /// The tracks, by album, then in the order of each album.
  final List<Track> tracks;
}
