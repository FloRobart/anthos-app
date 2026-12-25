import 'package:anthos_app/domain/models/library/track_ordering.dart';
import 'package:anthos_app/domain/models/library/track_texts.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_sort.dart';

/// Remembers the last order of each sort. The library changes far more often than what its sorts
/// compare: a "+" changes a frequency, not a title. Sorting thousands of tracks again at each "+"
/// would make the lists stutter, while checking that nothing compared changed is quick.
class TrackOrderCache {
  final Map<TrackSort, _CachedOrder> _ordersBySort = {};

  /// Sorts a copy of [tracks] in the order [sort], reusing the last order when it still holds.
  List<Track> sort(List<Track> tracks, TrackSort sort) {
    final sortStates = [
      for (final track in tracks) _readSortState(track, sort),
    ];

    final cachedOrder = _ordersBySort[sort];
    if (cachedOrder != null &&
        _haveSameStates(cachedOrder.sortStates, sortStates)) {
      return _applyOrder(cachedOrder.fingerprints, tracks);
    }

    final sortedTracks = sortTracks(tracks, sort);
    _ordersBySort[sort] = _CachedOrder(
      sortStates: sortStates,
      fingerprints: [for (final track in sortedTracks) track.fingerprint],
    );
    return sortedTracks;
  }

  /// What the sort [sort] compares of a track: the order holds while it stays the same.
  Object _readSortState(Track track, TrackSort sort) {
    final texts = TrackTexts.of(track);

    return switch (sort) {
      TrackSort.title => texts,
      TrackSort.artist ||
      TrackSort.album => (texts, track.discNumber, track.trackNumber),
      TrackSort.recentlyAdded => (texts, track.addedAt),
      TrackSort.mostPlayed => (texts, track.playCount),
      TrackSort.frequency => (texts, track.weightLevel),
    };
  }

  bool _haveSameStates(List<Object> cachedStates, List<Object> states) {
    if (cachedStates.length != states.length) return false;

    for (var index = 0; index < states.length; index++) {
      if (cachedStates[index] != states[index]) return false;
    }

    return true;
  }

  /// The tracks given, in the order of the fingerprints: the tracks are the new ones, with their
  /// new frequency, in the order computed before.
  List<Track> _applyOrder(List<String> fingerprints, List<Track> tracks) {
    final tracksByFingerprint = {
      for (final track in tracks) track.fingerprint: track,
    };

    return [
      for (final fingerprint in fingerprints) tracksByFingerprint[fingerprint]!,
    ];
  }
}

class _CachedOrder {
  const _CachedOrder({required this.sortStates, required this.fingerprints});

  /// What the sort compared, track by track, in the order of the tracks given to it.
  final List<Object> sortStates;
  final List<String> fingerprints;
}
