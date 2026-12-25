import 'dart:async';
import 'dart:collection';

import 'package:anthos_app/data/repositories/library/library_editor.dart';
import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/domain/models/library/library_snapshot.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';

/// Holds the library in memory, where every screen reads it without waiting, and writes each of
/// its changes in the storage of the device, in the background.
class LibraryStore {
  LibraryStore({required this._storage});

  final LibraryStorage _storage;
  final BehaviorSubject<LibrarySnapshot> _snapshots = BehaviorSubject.seeded(
    const LibrarySnapshot.loading(),
  );
  final Completer<void> _loadCompleter = Completer<void>();
  final StreamController<void> _localChanges = StreamController.broadcast();

  LibraryState _state = const LibraryState.empty();
  Future<void>? _loading;
  Future<void> _pendingWrites = Future.value();

  LibraryState get state => _state;

  LibrarySnapshot get snapshot => _snapshots.value;

  /// The library at each change, starting with the current one.
  Stream<LibrarySnapshot> get snapshots => _snapshots.stream;

  /// Emits after each change the server has not received yet: the user changed a frequency, a
  /// playlist, or the scan found new music.
  Stream<void> get localChanges => _localChanges.stream;

  /// Completes once the library is read from the storage.
  Future<void> get ready => _loadCompleter.future;

  bool get isLoaded => _loadCompleter.isCompleted;

  /// Reads the library from the storage. A library that cannot be read starts empty: the scan of
  /// the device and the synchronisation fill it again.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      _state = _buildState(await _storage.load());
    } catch (error, stackTrace) {
      debugPrint('Failed to read the library: $error\n$stackTrace');
    }

    _loadCompleter.complete();
    edit(_addMissingFavorites);
    _publish();
  }

  /// Applies [change] to the library, shows the new library and writes the change in the storage.
  /// Returns what [change] returns.
  T edit<T>(T Function(LibraryEditor editor) change) {
    if (!isLoaded) throw StateError('The library is not read yet');

    final editor = LibraryEditor(_state);
    final result = change(editor);
    if (!editor.hasChanges) return result;

    _state = editor.buildState();
    if (editor.hasVisibleChanges) _publish();
    if (editor.hasNewLocalChanges) _localChanges.add(null);
    _write(editor.buildChanges());

    return result;
  }

  /// Completes once every change is written in the storage.
  Future<void> flush() => _pendingWrites;

  /// Writes the changes one after the other, in their order.
  void _write(LibraryChanges changes) {
    _pendingWrites = _pendingWrites
        .then((_) => _storage.save(changes))
        .catchError((Object error) {
          debugPrint('Failed to write the library: $error');
        });
  }

  void _publish() {
    _snapshots.add(
      LibrarySnapshot(
        isLoaded: true,
        tracksByFingerprint: UnmodifiableMapView(_state.tracks),
        playlistsById: UnmodifiableMapView(_state.playlists),
        entriesByPlaylistId: UnmodifiableMapView(_state.entriesByPlaylistId),
      ),
    );
  }

  /// The favourites exist on every device, before any synchronisation.
  void _addMissingFavorites(LibraryEditor editor) {
    if (editor.playlist(Playlist.favoritesId) != null) return;

    editor.putPlaylist(Playlist.favorites());
  }

  /// The state in memory of the library read from the storage: each track gets the path of its
  /// file on this device, if it has one.
  LibraryState _buildState(StoredLibrary storedLibrary) {
    final localPathByFingerprint = <String, String>{};
    for (final file in storedLibrary.localFiles) {
      localPathByFingerprint.putIfAbsent(file.fingerprint, () => file.path);
    }

    final entriesByPlaylistId = <String, Map<String, PlaylistEntry>>{};
    for (final entry in storedLibrary.playlistEntries) {
      entriesByPlaylistId.putIfAbsent(
        entry.playlistId,
        () => {},
      )[entry.trackFingerprint] = entry;
    }

    return LibraryState(
      tracks: {
        for (final track in storedLibrary.tracks)
          track.fingerprint: track.copyWith(
            localPath: localPathByFingerprint[track.fingerprint],
          ),
      },
      playlists: {
        for (final playlist in storedLibrary.playlists) playlist.id: playlist,
      },
      entriesByPlaylistId: entriesByPlaylistId,
      localFilesByPath: {
        for (final file in storedLibrary.localFiles) file.path: file,
      },
      syncCursor: storedLibrary.syncCursor,
    );
  }
}
