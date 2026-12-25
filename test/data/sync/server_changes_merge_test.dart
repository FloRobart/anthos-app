import 'package:anthos_app/data/models/sync/server_rows.dart';
import 'package:anthos_app/data/repositories/library/server_changes_merge.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_library.dart';

void main() {
  final earlier = DateTime.utc(2026, 3, 1);
  final later = DateTime.utc(2026, 3, 2);

  ServerTrack buildServerTrack({
    String title = 'Titre du serveur',
    int weightLevel = 0,
    DateTime? weightChangedAt,
    bool isDeleted = false,
    DateTime? deletionChangedAt,
    int playCount = 0,
  }) {
    return ServerTrack(
      fingerprint: 'a',
      title: title,
      artist: null,
      album: null,
      albumArtist: null,
      genre: null,
      releaseYear: null,
      trackNumber: null,
      discNumber: null,
      duration: const Duration(minutes: 3),
      fileSize: 1000,
      fileExtension: 'mp3',
      isUploaded: true,
      hasCover: false,
      weightLevel: weightLevel,
      weightChangedAt: weightChangedAt,
      playCount: playCount,
      lastPlayedAt: null,
      isDeleted: isDeleted,
      deletionChangedAt: deletionChangedAt,
    );
  }

  group('mergeServerTrack', () {
    test('takes the frequency changed last, wherever it was changed', () {
      final localTrack = buildTestTrack(
        'a',
        weightLevel: 2,
      ).copyWith(weightChangedAt: earlier);

      final mergedTrack = mergeServerTrack(
        localTrack,
        buildServerTrack(weightLevel: 7, weightChangedAt: later),
        receivedAt: later,
      );

      expect(mergedTrack.weightLevel, 7);
      expect(mergedTrack.weightChangedAt, later);
    });

    test(
      'keeps a frequency of this device changed after the one of the server',
      () {
        final localTrack = buildTestTrack(
          'a',
          weightLevel: 2,
        ).copyWith(weightChangedAt: later);

        final mergedTrack = mergeServerTrack(
          localTrack,
          buildServerTrack(weightLevel: 7, weightChangedAt: earlier),
          receivedAt: later,
        );

        expect(mergedTrack.weightLevel, 2);
      },
    );

    test('keeps the tags of the file of this device, and takes the counts of the server', () {
      final localTrack = buildTestTrack('a', title: 'Titre du fichier');

      final mergedTrack = mergeServerTrack(
        localTrack,
        buildServerTrack(playCount: 12),
        receivedAt: later,
      );

      expect(mergedTrack.title, 'Titre du fichier');
      expect(mergedTrack.syncedPlayCount, 12);
      expect(mergedTrack.isUploaded, isTrue);
      expect(mergedTrack.isKnownByServer, isTrue);
    });

    test('hides a track hidden later on another device', () {
      final mergedTrack = mergeServerTrack(
        buildTestTrack('a'),
        buildServerTrack(isDeleted: true, deletionChangedAt: later),
        receivedAt: later,
      );

      expect(mergedTrack.isDeleted, isTrue);
    });

    test('builds a track this device does not know, without file on it', () {
      final mergedTrack = mergeServerTrack(
        null,
        buildServerTrack(),
        receivedAt: later,
      );

      expect(mergedTrack.title, 'Titre du serveur');
      expect(mergedTrack.localPath, isNull);
      expect(mergedTrack.isPlayable(canStream: true), isTrue);
      expect(mergedTrack.isPlayable(canStream: false), isFalse);
    });
  });

  group('mergeServerPlaylist', () {
    test('keeps a playlist renamed on this device after the server', () {
      final localPlaylist = Playlist(
        id: 'p',
        name: 'Nom local',
        modifiedAt: later,
      );

      final mergedPlaylist = mergeServerPlaylist(
        localPlaylist,
        ServerPlaylist(
          id: 'p',
          name: 'Nom du serveur',
          isFavorites: false,
          modifiedAt: earlier,
          isDeleted: false,
        ),
      );

      expect(mergedPlaylist.name, 'Nom local');
    });
  });
}
