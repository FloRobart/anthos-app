import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/utils/search_text.dart';

/// The texts of a track the way the searches and the sorts compare them.
class TrackTexts {
  TrackTexts._(Track track)
    : _sourceTitle = track.title,
      _sourceArtist = track.artist,
      _sourceAlbum = track.album,
      _sourceAlbumArtist = track.albumArtist,
      _sourceGenre = track.genre,
      title = normalizeSearchText(track.title),
      artist = normalizeSearchText(track.artist ?? track.albumArtist ?? ''),
      album = normalizeSearchText(track.album ?? ''),
      albumArtist = normalizeSearchText(track.albumArtistOrArtist ?? '') {
    searchText = [
      title,
      artist,
      album,
      albumArtist,
      normalizeSearchText(track.genre ?? ''),
    ].join(' ');
  }

  /* Kept across the versions of the library, which change far more often than the tags: a "+" on
     a track would otherwise compute the texts of every track again */
  static final Map<String, TrackTexts> _textsByFingerprint = {};

  final String? _sourceTitle;
  final String? _sourceArtist;
  final String? _sourceAlbum;
  final String? _sourceAlbumArtist;
  final String? _sourceGenre;

  final String title;
  final String artist;
  final String album;
  final String albumArtist;
  late final String searchText;

  /// The texts of [track], computed again only when its tags changed.
  static TrackTexts of(Track track) {
    final knownTexts = _textsByFingerprint[track.fingerprint];
    if (knownTexts != null && knownTexts._isComputedFrom(track)) {
      return knownTexts;
    }

    final texts = TrackTexts._(track);
    _textsByFingerprint[track.fingerprint] = texts;
    return texts;
  }

  bool _isComputedFrom(Track track) {
    return _sourceTitle == track.title &&
        _sourceArtist == track.artist &&
        _sourceAlbum == track.album &&
        _sourceAlbumArtist == track.albumArtist &&
        _sourceGenre == track.genre;
  }
}
