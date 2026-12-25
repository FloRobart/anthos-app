import 'package:anthos_app/domain/models/library/track_texts.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_sort.dart';

/* A track without a number goes after the numbered ones of its disc */
const int _unknownTrackNumber = 1 << 30;

/// Sorts a copy of [tracks] in the order [sort].
List<Track> sortTracks(Iterable<Track> tracks, TrackSort sort) {
  final comparator = switch (sort) {
    TrackSort.title => compareByTitle,
    TrackSort.artist => compareByArtist,
    TrackSort.album => compareByAlbum,
    TrackSort.recentlyAdded => _compareByAddition,
    TrackSort.mostPlayed => _compareByPlays,
    TrackSort.frequency => _compareByFrequency,
  };

  return tracks.toList()..sort(comparator);
}

int compareByTitle(Track first, Track second) {
  final firstTexts = TrackTexts.of(first);
  final secondTexts = TrackTexts.of(second);

  final titleOrder = compareTexts(firstTexts.title, secondTexts.title);
  if (titleOrder != 0) return titleOrder;

  return compareTexts(firstTexts.artist, secondTexts.artist);
}

int compareByArtist(Track first, Track second) {
  final artistOrder = compareTexts(
    TrackTexts.of(first).artist,
    TrackTexts.of(second).artist,
  );
  if (artistOrder != 0) return artistOrder;

  return compareByAlbum(first, second);
}

int compareByAlbum(Track first, Track second) {
  final albumOrder = compareTexts(
    TrackTexts.of(first).album,
    TrackTexts.of(second).album,
  );
  if (albumOrder != 0) return albumOrder;

  return compareInAlbum(first, second);
}

/// The order of the tracks of an album: by disc, then by number, then by title.
int compareInAlbum(Track first, Track second) {
  final discOrder = (first.discNumber ?? 1).compareTo(second.discNumber ?? 1);
  if (discOrder != 0) return discOrder;

  final numberOrder = (first.trackNumber ?? _unknownTrackNumber).compareTo(
    second.trackNumber ?? _unknownTrackNumber,
  );
  if (numberOrder != 0) return numberOrder;

  return compareByTitle(first, second);
}

/// Compares two normalised texts, the empty ones (unknown artist, no album) last.
int compareTexts(String first, String second) {
  if (first.isEmpty != second.isEmpty) return first.isEmpty ? 1 : -1;

  return first.compareTo(second);
}

int _compareByAddition(Track first, Track second) {
  final additionOrder = second.addedAt.compareTo(first.addedAt);
  if (additionOrder != 0) return additionOrder;

  return compareByTitle(first, second);
}

int _compareByPlays(Track first, Track second) {
  final playOrder = second.playCount.compareTo(first.playCount);
  if (playOrder != 0) return playOrder;

  return compareByTitle(first, second);
}

int _compareByFrequency(Track first, Track second) {
  final frequencyOrder = second.weightLevel.compareTo(first.weightLevel);
  if (frequencyOrder != 0) return frequencyOrder;

  return compareByTitle(first, second);
}
