import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/models/library/playlist_record_mapper.dart';
import 'package:anthos_app/data/models/library/track_record_mapper.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:sembast/sembast.dart';

/// The library as the storage of the device keeps it.
class StoredLibrary {
  const StoredLibrary({
    required this.tracks,
    required this.localFiles,
    required this.playlists,
    required this.playlistEntries,
    required this.syncCursor,
  });

  final List<Track> tracks;
  final List<LocalFileRecord> localFiles;
  final List<Playlist> playlists;
  final List<PlaylistEntry> playlistEntries;

  /// The last version of the server this device received.
  final int syncCursor;
}

/// The changes of the library to write in the storage.
class LibraryChanges {
  const LibraryChanges({
    this.savedTracks = const [],
    this.deletedTrackFingerprints = const [],
    this.savedLocalFiles = const [],
    this.deletedLocalFilePaths = const [],
    this.savedPlaylists = const [],
    this.savedPlaylistEntries = const [],
    this.syncCursor,
  });

  final Iterable<Track> savedTracks;
  final Iterable<String> deletedTrackFingerprints;
  final Iterable<LocalFileRecord> savedLocalFiles;
  final Iterable<String> deletedLocalFilePaths;
  final Iterable<Playlist> savedPlaylists;
  final Iterable<PlaylistEntry> savedPlaylistEntries;
  final int? syncCursor;
}

/// Keeps the library in the database of the device (sembast): a file on Android and on the
/// computers, the IndexedDB of the browser on the web.
class LibraryStorage {
  LibraryStorage({required this._openDatabase});

  static final _tracksStore = stringMapStoreFactory.store('tracks');
  static final _localFilesStore = stringMapStoreFactory.store('local_files');
  static final _playlistsStore = stringMapStoreFactory.store('playlists');
  static final _playlistEntriesStore = stringMapStoreFactory.store(
    'playlist_entries',
  );
  static final _metadataStore = StoreRef<String, Object?>('metadata');
  static const String _syncCursorKey = 'sync_cursor';

  final Future<Database> Function() _openDatabase;
  late final Future<Database> _database = _openDatabase();

  /// Reads the whole library.
  Future<StoredLibrary> load() async {
    final database = await _database;

    final trackRecords = await _tracksStore.find(database);
    final localFileRecords = await _localFilesStore.find(database);
    final playlistRecords = await _playlistsStore.find(database);
    final entryRecords = await _playlistEntriesStore.find(database);
    final syncCursor = await _metadataStore
        .record(_syncCursorKey)
        .get(database);

    return StoredLibrary(
      tracks: [
        for (final record in trackRecords)
          trackFromRecord(record.key, record.value),
      ],
      localFiles: [
        for (final record in localFileRecords)
          ?LocalFileRecord.fromRecord(record.key, record.value),
      ],
      playlists: [
        for (final record in playlistRecords)
          playlistFromRecord(record.key, record.value),
      ],
      playlistEntries: [
        for (final record in entryRecords)
          ?playlistEntryFromRecord(record.value),
      ],
      syncCursor: syncCursor is int ? syncCursor : 0,
    );
  }

  /// Writes the changes in one transaction: all of them, or none.
  Future<void> save(LibraryChanges changes) async {
    final database = await _database;

    await database.transaction((transaction) async {
      await _saveTracks(transaction, changes);
      await _saveLocalFiles(transaction, changes);
      await _savePlaylists(transaction, changes);
      await _saveSyncCursor(transaction, changes.syncCursor);
    });
  }

  Future<void> _saveTracks(
    Transaction transaction,
    LibraryChanges changes,
  ) async {
    final tracks = changes.savedTracks.toList();
    await _tracksStore
        .records([for (final track in tracks) track.fingerprint])
        .put(transaction, [for (final track in tracks) trackToRecord(track)]);

    await _tracksStore
        .records(changes.deletedTrackFingerprints)
        .delete(transaction);
  }

  Future<void> _saveLocalFiles(
    Transaction transaction,
    LibraryChanges changes,
  ) async {
    final files = changes.savedLocalFiles.toList();
    await _localFilesStore.records([for (final file in files) file.path]).put(
      transaction,
      [for (final file in files) file.toRecord()],
    );

    await _localFilesStore
        .records(changes.deletedLocalFilePaths)
        .delete(transaction);
  }

  Future<void> _savePlaylists(
    Transaction transaction,
    LibraryChanges changes,
  ) async {
    final playlists = changes.savedPlaylists.toList();
    await _playlistsStore
        .records([for (final playlist in playlists) playlist.id])
        .put(transaction, [
          for (final playlist in playlists) playlistToRecord(playlist),
        ]);

    final entries = changes.savedPlaylistEntries.toList();
    await _playlistEntriesStore
        .records([for (final entry in entries) entry.key])
        .put(transaction, [
          for (final entry in entries) playlistEntryToRecord(entry),
        ]);
  }

  Future<void> _saveSyncCursor(Transaction transaction, int? syncCursor) async {
    if (syncCursor == null) return;

    await _metadataStore.record(_syncCursorKey).put(transaction, syncCursor);
  }
}
