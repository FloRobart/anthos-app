import 'package:anthos_app/data/models/scan/scanned_track_file.dart';
import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/library/local_files_repository.dart';
import 'package:anthos_app/data/services/sync/transfer_inventory.dart';
import 'package:anthos_app/domain/models/sync/failed_transfer.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_library_storage.dart';
import '../../helpers/test_library.dart';

void main() {
  /// A library already read, holding [tracks] and none of the files of this device.
  Future<LibraryStore> buildLoadedStore({List<Track> tracks = const []}) async {
    final store = LibraryStore(
      storage: FakeLibraryStorage(
        Future.value(
          StoredLibrary(
            tracks: tracks,
            localFiles: const [],
            playlists: const [],
            playlistEntries: const [],
            syncCursor: 0,
          ),
        ),
      ),
    );

    await store.load();
    return store;
  }

  /// A music file found by a scan. Two files with the same content have the same [fingerprint].
  ScannedTrackFile buildScannedFile(
    String path, {
    required String fingerprint,
    int modifiedAtMilliseconds = 0,
  }) {
    return ScannedTrackFile(
      path: path,
      fingerprint: fingerprint,
      size: 1000,
      modifiedAtMilliseconds: modifiedAtMilliseconds,
      fileExtension: 'mp3',
      title: 'Titre',
      artist: null,
      album: null,
      albumArtist: null,
      genre: null,
      releaseYear: null,
      trackNumber: null,
      discNumber: null,
      duration: const Duration(minutes: 3),
    );
  }

  group('addScannedFiles', () {
    test('makes a single track of two copies of a file, in two folders and with two dates', () async {
      final store = await buildLoadedStore();

      LocalFilesRepository(store: store).addScannedFiles([
        buildScannedFile(
          '/music/Album/titre.mp3',
          fingerprint: 'a',
          modifiedAtMilliseconds: 1000,
        ),
        buildScannedFile(
          '/music/Copies/titre (1).mp3',
          fingerprint: 'a',
          modifiedAtMilliseconds: 2000,
        ),
      ]);

      expect(store.state.tracks.keys, ['a']);
    });

    test('adds a copy of a file the library already has to its track, which keeps its frequency', () async {
      /* Imported first by another device: this one only knows it from the server */
      final store = await buildLoadedStore(
        tracks: [
          buildTestTrack(
            'a',
            weightLevel: 4,
            localPath: null,
            isUploaded: true,
          ),
        ],
      );

      LocalFilesRepository(store: store).addScannedFiles([
        buildScannedFile('/music/titre.mp3', fingerprint: 'a'),
      ]);

      final track = store.state.tracks['a'];
      expect(store.state.tracks.keys, ['a']);
      expect(track?.weightLevel, 4);
      expect(track?.localPath, '/music/titre.mp3');
    });
  });

  group('removeFiles', () {
    /* The backups of other applications, once the scans leave them out: they were never uploaded */
    test(
      'hides a track that was never uploaded, and has nothing left to send',
      () async {
        final store = await buildLoadedStore();
        final repository = LocalFilesRepository(store: store)
          ..addScannedFiles([
            buildScannedFile('/backups/AutoBackup.wav', fingerprint: 'a'),
          ]);

        repository.removeFiles(['/backups/AutoBackup.wav']);

        final track = store.state.tracks['a']!;
        final inventory = TransferInventory(
          library: store.state,
          failuresByFingerprint: const {'a': TransferFailure.refused},
        );
        expect(track.isPlayable(canStream: true), isFalse);
        expect(
          inventory.countUploads(isEnabled: true).failedTransfers,
          isEmpty,
        );
        expect(
          inventory.countDownloads(isEnabled: true).failedTransfers,
          isEmpty,
        );
      },
    );
  });
}
