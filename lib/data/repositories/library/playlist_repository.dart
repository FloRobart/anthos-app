import 'package:anthos_app/data/repositories/library/library_editor.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/utils/clock.dart';
import 'package:uuid/uuid.dart';

/* Below this gap between two positions, the positions of the playlist are written again */
const double _smallestPositionGap = 1e-6;

/// The changes the user makes to the playlists and to the favourites.
class PlaylistRepository {
  const PlaylistRepository({required this.store});

  final LibraryStore store;

  /// Creates an empty playlist. Returns its id.
  String createPlaylist(String name) {
    final playlist = Playlist(
      id: const Uuid().v4(),
      name: name.trim(),
      modifiedAt: currentTime(),
      localRevision: 1,
    );

    store.edit((editor) => editor.putPlaylist(playlist));
    return playlist.id;
  }

  void renamePlaylist(String playlistId, String name) {
    _changePlaylist(
      playlistId,
      (playlist) => playlist.copyWith(name: name.trim()),
    );
  }

  /// Deletes a playlist on every device. The favourites cannot be deleted.
  void deletePlaylist(String playlistId) {
    if (playlistId == Playlist.favoritesId) return;

    _changePlaylist(
      playlistId,
      (playlist) => playlist.copyWith(isDeleted: true),
    );
  }

  /// Adds tracks at the end of a playlist. The ones already in it stay where they are.
  void addTracks(String playlistId, List<String> fingerprints) {
    store.edit((editor) {
      var nextPosition = _findLastPosition(editor, playlistId) + 1;

      for (final fingerprint in fingerprints) {
        final entry = editor.entriesOf(playlistId)[fingerprint];
        if (entry != null && !entry.isDeleted) continue;

        _putEntry(
          editor,
          playlistId,
          fingerprint,
          sortPosition: nextPosition,
          previousEntry: entry,
        );
        nextPosition++;
      }
    });
  }

  void removeTracks(String playlistId, List<String> fingerprints) {
    store.edit((editor) {
      for (final fingerprint in fingerprints) {
        final entry = editor.entriesOf(playlistId)[fingerprint];
        if (entry == null || entry.isDeleted) continue;

        _putEntry(
          editor,
          playlistId,
          fingerprint,
          sortPosition: entry.sortPosition,
          previousEntry: entry,
          isDeleted: true,
        );
      }
    });
  }

  /// Adds tracks to the favourites, or removes them.
  void setFavorite(List<String> fingerprints, {required bool isFavorite}) {
    if (isFavorite) {
      addTracks(Playlist.favoritesId, fingerprints);
      return;
    }

    removeTracks(Playlist.favoritesId, fingerprints);
  }

  /// Moves a track of a playlist between two others: [previousFingerprint] before it, and
  /// [nextFingerprint] after it, null at the start or at the end of the playlist.
  void moveTrack(
    String playlistId,
    String fingerprint, {
    required String? previousFingerprint,
    required String? nextFingerprint,
  }) {
    store.edit((editor) {
      final entry = editor.entriesOf(playlistId)[fingerprint];
      if (entry == null) return;

      final previousPosition = _positionOf(
        editor,
        playlistId,
        previousFingerprint,
      );
      final nextPosition = _positionOf(editor, playlistId, nextFingerprint);
      final hasRoom =
          previousPosition == null ||
          nextPosition == null ||
          nextPosition - previousPosition > _smallestPositionGap;

      if (!hasRoom) _spreadPositions(editor, playlistId);

      _putEntry(
        editor,
        playlistId,
        fingerprint,
        sortPosition: _positionBetween(
          _positionOf(editor, playlistId, previousFingerprint),
          _positionOf(editor, playlistId, nextFingerprint),
        ),
        previousEntry: entry,
      );
    });
  }

  void _changePlaylist(String playlistId, Playlist Function(Playlist) change) {
    store.edit((editor) {
      final playlist = editor.playlist(playlistId);
      if (playlist == null) return;

      editor.putPlaylist(
        change(playlist).copyWith(
          modifiedAt: currentTime(),
          localRevision: playlist.localRevision + 1,
        ),
      );
    });
  }

  void _putEntry(
    LibraryEditor editor,
    String playlistId,
    String fingerprint, {
    required double sortPosition,
    required PlaylistEntry? previousEntry,
    bool isDeleted = false,
  }) {
    editor.putEntry(
      PlaylistEntry(
        playlistId: playlistId,
        trackFingerprint: fingerprint,
        sortPosition: sortPosition,
        modifiedAt: currentTime(),
        isDeleted: isDeleted,
        localRevision: (previousEntry?.localRevision ?? 0) + 1,
      ),
    );
  }

  double _findLastPosition(LibraryEditor editor, String playlistId) {
    var lastPosition = 0.0;

    for (final entry in editor.entriesOf(playlistId).values) {
      if (!entry.isDeleted && entry.sortPosition > lastPosition) {
        lastPosition = entry.sortPosition;
      }
    }

    return lastPosition;
  }

  double? _positionOf(
    LibraryEditor editor,
    String playlistId,
    String? fingerprint,
  ) {
    if (fingerprint == null) return null;

    return editor.entriesOf(playlistId)[fingerprint]?.sortPosition;
  }

  double _positionBetween(double? previousPosition, double? nextPosition) {
    if (previousPosition == null && nextPosition == null) return 1;
    if (previousPosition == null) return nextPosition! - 1;
    if (nextPosition == null) return previousPosition + 1;

    return (previousPosition + nextPosition) / 2;
  }

  /// Writes the positions of the playlist again, one apart, in their order: after many moves,
  /// two neighbours may get too close for a track to go between them.
  void _spreadPositions(LibraryEditor editor, String playlistId) {
    final entries =
        editor
            .entriesOf(playlistId)
            .values
            .where((entry) => !entry.isDeleted)
            .toList()
          ..sort(
            (first, second) =>
                first.sortPosition.compareTo(second.sortPosition),
          );

    for (var index = 0; index < entries.length; index++) {
      _putEntry(
        editor,
        playlistId,
        entries[index].trackFingerprint,
        sortPosition: (index + 1).toDouble(),
        previousEntry: entries[index],
      );
    }
  }
}
