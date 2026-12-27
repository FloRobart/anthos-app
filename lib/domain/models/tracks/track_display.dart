import 'package:anthos_app/domain/models/tracks/track.dart';

const String unknownArtistName = 'Artiste inconnu';
const String unknownAlbumName = 'Album inconnu';

/// The texts of a track as the screens show them: a missing tag gets a name.
extension TrackDisplay on Track {
  String get displayArtist => artist ?? albumArtist ?? unknownArtistName;

  String get displayAlbum => album ?? unknownAlbumName;

  /// The artist, followed by the album when it is known.
  String get displayArtistAndAlbum {
    return album == null ? displayArtist : '$displayArtist · $album';
  }
}
