import 'dart:math';

import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_sort.dart';
import 'package:anthos_app/domain/shuffle/weighted_track_picker.dart';

/// Decides the order of the playback: the current track, the tracks the user asked to play next
/// ("À suivre"), then the tracks of the source, drawn at random by their frequency or in order.
/// It only decides: the engine plays what it says.
class PlaybackQueue {
  PlaybackQueue({Random? random, this.picker = const WeightedTrackPicker()})
    : _random = random ?? Random();

  final WeightedTrackPicker picker;
  final Random _random;

  QueueSnapshot _snapshot = const QueueSnapshot();

  /// The order in which the library lists its tracks: the playback in order follows it.
  TrackSort librarySort = TrackSort.title;

  QueueSnapshot get snapshot => _snapshot;

  String? get currentFingerprint => _snapshot.currentFingerprint;

  PlaybackSource get source => _snapshot.source;

  /// Takes back the queue of the last launch of the application.
  void restore(QueueSnapshot snapshot) => _snapshot = snapshot;

  /// The tracks of the source that can be played now, in their order.
  List<Track> sourceTracks(PlayableLibrary library) {
    return library.tracksOfSource(source, librarySort: librarySort);
  }

  /*==========================================================================*/
  /* Moving in the queue                                                      */
  /*==========================================================================*/

  /// Starts playing [newSource], from [firstFingerprint], or else from the first track of the
  /// source (in order) or from a track drawn (shuffle). Returns the track to play, null when the
  /// source has none.
  String? start(
    PlaybackSource newSource,
    PlayableLibrary library, {
    String? firstFingerprint,
    bool? isShuffleEnabled,
  }) {
    _removeRewoundTracks();
    _snapshot = _snapshot.copyWith(
      source: newSource,
      isShuffleEnabled: isShuffleEnabled ?? _snapshot.isShuffleEnabled,
      nextSourceFingerprint: null,
    );

    final firstTrack = firstFingerprint ?? _chooseFirstTrack(library);
    if (firstTrack == null) return null;

    _snapshot = _snapshot.copyWith(lastSourceFingerprint: firstTrack);
    _moveTo(firstTrack);
    return firstTrack;
  }

  /// The track that follows the current one: the first of "À suivre", or the next track of the
  /// source, chosen once and kept so that it can be loaded in advance. Null at the end of a source
  /// played in order without repeat.
  String? prepareNext(PlayableLibrary library) {
    _removeUnplayableUpNext(library);

    final upNext = _snapshot.upNextFingerprints;
    if (upNext.isNotEmpty) return upNext.first;

    return _prepareNextSourceTrack(library);
  }

  /// Moves to the track that follows the current one. Returns it, null when there is none.
  String? moveToNext(PlayableLibrary library) {
    final nextFingerprint = prepareNext(library);
    if (nextFingerprint == null) return null;

    final upNext = _snapshot.upNextFingerprints;
    _snapshot = upNext.isNotEmpty
        ? _buildSnapshotWithUpNext(upNext.sublist(1))
        : _snapshot.copyWith(
            nextSourceFingerprint: null,
            lastSourceFingerprint: nextFingerprint,
          );

    _moveTo(nextFingerprint);
    return nextFingerprint;
  }

  /// Whether a track was played before the current one: [moveToPrevious] goes back to it.
  bool hasPrevious(PlayableLibrary library) {
    return _snapshot.historyFingerprints.any(
      (fingerprint) => library.playableTrack(fingerprint) != null,
    );
  }

  /// Moves back to the track played before. The current track goes first in "À suivre", so that
  /// "next" comes back to it. Returns null when no track was played before.
  String? moveToPrevious(PlayableLibrary library) {
    final history = [..._snapshot.historyFingerprints];
    while (history.isNotEmpty && library.playableTrack(history.last) == null) {
      history.removeLast();
    }
    if (history.isEmpty) return null;

    final previousFingerprint = history.removeLast();
    final currentFingerprint = _snapshot.currentFingerprint;

    _snapshot = _snapshot.copyWith(
      currentFingerprint: previousFingerprint,
      historyFingerprints: history,
      rewoundFingerprints: [
        ?currentFingerprint,
        ..._snapshot.rewoundFingerprints,
      ],
      upNextFingerprints: [
        ?currentFingerprint,
        ..._snapshot.upNextFingerprints,
      ],
    );
    return previousFingerprint;
  }

  /// Plays now the track at [index] of "À suivre": the tracks before it leave "À suivre".
  String? jumpToUpNext(int index) {
    final upNext = _snapshot.upNextFingerprints;
    if (index < 0 || index >= upNext.length) return null;

    _setUpNext(upNext.sublist(index + 1));
    _moveTo(upNext[index]);
    return upNext[index];
  }

  /*==========================================================================*/
  /* "À suivre"                                                               */
  /*==========================================================================*/

  /// Puts tracks first in "À suivre", in their order.
  void playNext(List<String> fingerprints) {
    _setUpNext([...fingerprints, ..._snapshot.upNextFingerprints]);
  }

  /// Puts tracks at the end of "À suivre".
  void addToUpNext(List<String> fingerprints) {
    _setUpNext([..._snapshot.upNextFingerprints, ...fingerprints]);
  }

  void removeFromUpNext(int index) {
    final upNext = [..._snapshot.upNextFingerprints];
    if (index < 0 || index >= upNext.length) return;

    upNext.removeAt(index);
    _setUpNext(upNext);
  }

  /// Moves a track of "À suivre" from [oldIndex] to [newIndex], the index it gets once moved.
  void moveInUpNext(int oldIndex, int newIndex) {
    final upNext = [..._snapshot.upNextFingerprints];
    if (oldIndex < 0 || oldIndex >= upNext.length) return;

    final fingerprint = upNext.removeAt(oldIndex);
    upNext.insert(newIndex.clamp(0, upNext.length), fingerprint);
    _setUpNext(upNext);
  }

  void clearUpNext() => _setUpNext(const []);

  /*==========================================================================*/
  /* Modes                                                                    */
  /*==========================================================================*/

  void setShuffleEnabled(bool isShuffleEnabled) {
    _snapshot = _snapshot.copyWith(
      isShuffleEnabled: isShuffleEnabled,
      nextSourceFingerprint: null,
    );
  }

  void setRepeatMode(PlaybackRepeatMode repeatMode) {
    _snapshot = _snapshot.copyWith(repeatMode: repeatMode);
  }

  /// Forgets the track drawn to follow, so that the next one is drawn again: the source or the
  /// frequencies changed.
  void forgetNextSourceTrack() {
    _snapshot = _snapshot.copyWith(nextSourceFingerprint: null);
  }

  /*==========================================================================*/
  /* Choice of the tracks of the source                                       */
  /*==========================================================================*/

  String? _chooseFirstTrack(PlayableLibrary library) {
    final tracks = sourceTracks(library);
    if (tracks.isEmpty) return null;

    if (!_snapshot.isShuffleEnabled) return tracks.first.fingerprint;

    return _drawTrack(tracks);
  }

  /// The next track of the source. Drawn at random, it is kept until it is played; in order, it
  /// is computed again each time, from the track played last.
  String? _prepareNextSourceTrack(PlayableLibrary library) {
    final tracks = sourceTracks(library);
    final keptFingerprint = _snapshot.nextSourceFingerprint;
    if (_snapshot.isShuffleEnabled &&
        keptFingerprint != null &&
        tracks.any((track) => track.fingerprint == keptFingerprint)) {
      return keptFingerprint;
    }

    final nextFingerprint = _snapshot.isShuffleEnabled
        ? _drawTrack(tracks)
        : _findNextInOrder(tracks);
    _snapshot = _snapshot.copyWith(nextSourceFingerprint: nextFingerprint);

    return nextFingerprint;
  }

  String? _drawTrack(List<Track> tracks) {
    final drawnTrack = picker.pickNext(
      pool: tracks,
      recentFingerprints: [
        ..._snapshot.historyFingerprints,
        ?_snapshot.currentFingerprint,
      ],
      random: _random,
    );

    return drawnTrack?.fingerprint;
  }

  /// The track after the last one played from the source. At the end of the source: the first
  /// track again when the playback repeats, none otherwise.
  String? _findNextInOrder(List<Track> tracks) {
    if (tracks.isEmpty) return null;

    final lastIndex = _findLastPlayedIndex(tracks);
    if (lastIndex == null) return tracks.first.fingerprint;
    if (lastIndex + 1 < tracks.length) return tracks[lastIndex + 1].fingerprint;

    final repeatsAll = _snapshot.repeatMode == PlaybackRepeatMode.all;
    return repeatsAll ? tracks.first.fingerprint : null;
  }

  /// The index in [tracks] of the last track played from the source. When it has left the
  /// source (hidden, removed from the playlist), the latest track played that belongs to it.
  int? _findLastPlayedIndex(List<Track> tracks) {
    final indexByFingerprint = {
      for (var index = 0; index < tracks.length; index++)
        tracks[index].fingerprint: index,
    };
    final playedFingerprints = [
      ?_snapshot.lastSourceFingerprint,
      ?_snapshot.currentFingerprint,
      ..._snapshot.historyFingerprints.reversed,
    ];

    for (final fingerprint in playedFingerprints) {
      final index = indexByFingerprint[fingerprint];
      if (index != null) return index;
    }

    return null;
  }

  /*==========================================================================*/
  /* State                                                                    */
  /*==========================================================================*/

  /// Makes [fingerprint] the current track: the current one goes to the history.
  void _moveTo(String fingerprint) {
    final currentFingerprint = _snapshot.currentFingerprint;
    final history = [..._snapshot.historyFingerprints, ?currentFingerprint];
    final overflow = history.length - Constantes.maximumHistoryLength;

    _snapshot = _snapshot.copyWith(
      currentFingerprint: fingerprint,
      historyFingerprints: overflow > 0 ? history.sublist(overflow) : history,
    );
  }

  void _setUpNext(List<String> upNext) {
    _snapshot = _buildSnapshotWithUpNext(upNext);
  }

  /// The queue with another "À suivre". A track that left it is not a track put back by "previous"
  /// anymore: asked for again by the user, it is theirs.
  QueueSnapshot _buildSnapshotWithUpNext(List<String> upNext) {
    final remainingFingerprints = [...upNext];

    return _snapshot.copyWith(
      upNextFingerprints: List.unmodifiable(upNext),
      rewoundFingerprints: [
        for (final fingerprint in _snapshot.rewoundFingerprints)
          if (remainingFingerprints.remove(fingerprint)) fingerprint,
      ],
    );
  }

  /// Removes from "À suivre" the tracks put back there by "previous", and keeps the ones the user
  /// asked for.
  void _removeRewoundTracks() {
    final rewoundFingerprints = [..._snapshot.rewoundFingerprints];

    _setUpNext([
      for (final fingerprint in _snapshot.upNextFingerprints)
        if (!rewoundFingerprints.remove(fingerprint)) fingerprint,
    ]);
  }

  /// Removes from "À suivre" the tracks that cannot be played anymore: hidden, or out of reach.
  void _removeUnplayableUpNext(PlayableLibrary library) {
    final upNext = _snapshot.upNextFingerprints;
    final playableUpNext = [
      for (final fingerprint in upNext)
        if (library.playableTrack(fingerprint) != null) fingerprint,
    ];
    if (playableUpNext.length == upNext.length) return;

    _setUpNext(playableUpNext);
  }
}
