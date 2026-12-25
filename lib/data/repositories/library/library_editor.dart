import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';

/// The state of the library held in memory: what the editors start from.
class LibraryState {
  const LibraryState({
    required this.tracks,
    required this.playlists,
    required this.entriesByPlaylistId,
    required this.localFilesByPath,
    required this.syncCursor,
  });

  const LibraryState.empty()
    : tracks = const {},
      playlists = const {},
      entriesByPlaylistId = const {},
      localFilesByPath = const {},
      syncCursor = 0;

  final Map<String, Track> tracks;
  final Map<String, Playlist> playlists;
  final Map<String, Map<String, PlaylistEntry>> entriesByPlaylistId;
  final Map<String, LocalFileRecord> localFilesByPath;
  final int syncCursor;
}

/// Changes the library without touching the state it started from: each map is copied the first
/// time it changes, so that the screens keep a consistent library until the new one is shown.
class LibraryEditor {
  LibraryEditor(this._original);

  final LibraryState _original;

  Map<String, Track>? _tracks;
  Map<String, Playlist>? _playlists;
  Map<String, Map<String, PlaylistEntry>>? _entriesByPlaylistId;
  final Set<String> _copiedEntryPlaylistIds = {};
  Map<String, LocalFileRecord>? _localFilesByPath;
  int? _syncCursor;

  final Map<String, Track> _savedTracks = {};
  final Set<String> _deletedTrackFingerprints = {};
  final Map<String, LocalFileRecord> _savedLocalFiles = {};
  final Set<String> _deletedLocalFilePaths = {};
  final Map<String, Playlist> _savedPlaylists = {};
  final Map<String, PlaylistEntry> _savedPlaylistEntries = {};

  /*========*/
  /* TRACKS */
  /*========*/
  Map<String, Track> get tracks => _tracks ?? _original.tracks;

  Track? track(String fingerprint) => tracks[fingerprint];

  void putTrack(Track track) {
    (_tracks ??= Map.of(_original.tracks))[track.fingerprint] = track;
    _savedTracks[track.fingerprint] = track;
    _deletedTrackFingerprints.remove(track.fingerprint);
  }

  void removeTrack(String fingerprint) {
    (_tracks ??= Map.of(_original.tracks)).remove(fingerprint);
    _savedTracks.remove(fingerprint);
    _deletedTrackFingerprints.add(fingerprint);
  }

  /*=============*/
  /* LOCAL FILES */
  /*=============*/
  Map<String, LocalFileRecord> get localFilesByPath {
    return _localFilesByPath ?? _original.localFilesByPath;
  }

  void putLocalFile(LocalFileRecord file) {
    (_localFilesByPath ??= Map.of(_original.localFilesByPath))[file.path] =
        file;
    _savedLocalFiles[file.path] = file;
    _deletedLocalFilePaths.remove(file.path);
  }

  void removeLocalFile(String path) {
    (_localFilesByPath ??= Map.of(_original.localFilesByPath)).remove(path);
    _savedLocalFiles.remove(path);
    _deletedLocalFilePaths.add(path);
  }

  /*===========*/
  /* PLAYLISTS */
  /*===========*/
  Map<String, Playlist> get playlists => _playlists ?? _original.playlists;

  Playlist? playlist(String id) => playlists[id];

  void putPlaylist(Playlist playlist) {
    (_playlists ??= Map.of(_original.playlists))[playlist.id] = playlist;
    _savedPlaylists[playlist.id] = playlist;
  }

  Map<String, Map<String, PlaylistEntry>> get entriesByPlaylistId {
    return _entriesByPlaylistId ?? _original.entriesByPlaylistId;
  }

  /// The entries of a playlist, by the fingerprint of their track, deleted ones included.
  Map<String, PlaylistEntry> entriesOf(String playlistId) {
    return entriesByPlaylistId[playlistId] ?? const {};
  }

  void putEntry(PlaylistEntry entry) {
    final entriesByPlaylistId = _entriesByPlaylistId ??= Map.of(
      _original.entriesByPlaylistId,
    );

    /* The entries of the playlist are copied once, the other playlists are shared */
    if (_copiedEntryPlaylistIds.add(entry.playlistId)) {
      entriesByPlaylistId[entry.playlistId] = Map.of(
        entriesByPlaylistId[entry.playlistId] ?? const {},
      );
    }

    entriesByPlaylistId[entry.playlistId]![entry.trackFingerprint] = entry;
    _savedPlaylistEntries[entry.key] = entry;
  }

  /*=================*/
  /* SYNCHRONISATION */
  /*=================*/
  int get syncCursor => _syncCursor ?? _original.syncCursor;

  set syncCursor(int cursor) => _syncCursor = cursor;

  /*=========*/
  /* RESULTS */
  /*=========*/
  bool get hasChanges {
    return _tracks != null ||
        _playlists != null ||
        _entriesByPlaylistId != null ||
        _localFilesByPath != null ||
        _syncCursor != null;
  }

  /// Whether the screens must be shown a new library: the local files and the cursor are not part of it.
  bool get hasVisibleChanges {
    return _tracks != null ||
        _playlists != null ||
        _entriesByPlaylistId != null;
  }

  /// Whether the edit made changes the server has not received yet: a synchronisation must follow.
  bool get hasNewLocalChanges {
    return _savedTracks.values.any(_isNewLocalTrackChange) ||
        _savedPlaylists.values.any(_isNewLocalPlaylistChange) ||
        _savedPlaylistEntries.values.any(_isNewLocalEntryChange);
  }

  bool _isNewLocalTrackChange(Track track) {
    final originalTrack = _original.tracks[track.fingerprint];
    return track.hasLocalChanges &&
        track.localRevision != originalTrack?.localRevision;
  }

  bool _isNewLocalPlaylistChange(Playlist playlist) {
    final originalPlaylist = _original.playlists[playlist.id];
    return playlist.hasLocalChanges &&
        playlist.localRevision != originalPlaylist?.localRevision;
  }

  bool _isNewLocalEntryChange(PlaylistEntry entry) {
    final originalEntry = _original
        .entriesByPlaylistId[entry.playlistId]?[entry.trackFingerprint];
    return entry.hasLocalChanges &&
        entry.localRevision != originalEntry?.localRevision;
  }

  /// The state of the library once edited.
  LibraryState buildState() {
    return LibraryState(
      tracks: tracks,
      playlists: playlists,
      entriesByPlaylistId: entriesByPlaylistId,
      localFilesByPath: localFilesByPath,
      syncCursor: syncCursor,
    );
  }

  /// What the storage must write.
  LibraryChanges buildChanges() {
    return LibraryChanges(
      savedTracks: _savedTracks.values.toList(),
      deletedTrackFingerprints: _deletedTrackFingerprints.toList(),
      savedLocalFiles: _savedLocalFiles.values.toList(),
      deletedLocalFilePaths: _deletedLocalFilePaths.toList(),
      savedPlaylists: _savedPlaylists.values.toList(),
      savedPlaylistEntries: _savedPlaylistEntries.values.toList(),
      syncCursor: _syncCursor,
    );
  }
}
