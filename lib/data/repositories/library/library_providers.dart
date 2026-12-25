import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/library/local_files_repository.dart';
import 'package:anthos_app/data/repositories/library/playlist_repository.dart';
import 'package:anthos_app/data/repositories/library/sync_changes_repository.dart';
import 'package:anthos_app/data/repositories/library/track_repository.dart';
import 'package:anthos_app/data/services/database/open_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [LibraryStore]: one for the whole life of the application.
final libraryStoreProvider = Provider<LibraryStore>((ref) {
  return LibraryStore(
    storage: LibraryStorage(openDatabase: openAnthosDatabase),
  );
});

final localFilesRepositoryProvider = Provider<LocalFilesRepository>((ref) {
  return LocalFilesRepository(store: ref.read(libraryStoreProvider));
});

final trackRepositoryProvider = Provider<TrackRepository>((ref) {
  return TrackRepository(store: ref.read(libraryStoreProvider));
});

final playlistRepositoryProvider = Provider<PlaylistRepository>((ref) {
  return PlaylistRepository(store: ref.read(libraryStoreProvider));
});

final syncChangesRepositoryProvider = Provider<SyncChangesRepository>((ref) {
  return SyncChangesRepository(store: ref.read(libraryStoreProvider));
});
