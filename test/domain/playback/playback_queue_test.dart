import 'dart:math';

import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/playback/playback_queue.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_library.dart';

void main() {
  final playlist = Playlist(
    id: 'playlist',
    name: 'Soirée',
    modifiedAt: testDate,
  );
  final library = buildTestLibrary(
    [
      buildTestTrack('a', title: 'A'),
      buildTestTrack('b', title: 'B'),
      buildTestTrack('c', title: 'C'),
      buildTestTrack('d', title: 'D'),
      buildTestTrack('e', title: 'E'),
    ],
    playlists: {
      playlist: ['c', 'a', 'e'],
    },
  );

  PlaybackQueue startInOrder(
    PlaybackSource source, {
    String? firstFingerprint,
  }) {
    return PlaybackQueue(random: Random(3))..start(
      source,
      library,
      firstFingerprint: firstFingerprint,
      isShuffleEnabled: false,
    );
  }

  group('in order', () {
    test('follows the order of the playlist, and stops at its end', () {
      final queue = startInOrder(const PlaybackSource.playlist('playlist'));

      expect(queue.currentFingerprint, 'c');
      expect(queue.moveToNext(library), 'a');
      expect(queue.moveToNext(library), 'e');
      expect(queue.moveToNext(library), isNull);
    });

    test('starts again from the first track when the playback repeats', () {
      final queue = startInOrder(
        const PlaybackSource.playlist('playlist'),
        firstFingerprint: 'e',
      )..setRepeatMode(PlaybackRepeatMode.all);

      expect(queue.moveToNext(library), 'c');
    });

    test('goes on after the track chosen in the list', () {
      final queue = startInOrder(
        const PlaybackSource.library(),
        firstFingerprint: 'c',
      );

      expect(queue.moveToNext(library), 'd');
    });
  });

  group('"À suivre"', () {
    test('plays the tracks asked for before the ones of the source', () {
      final queue = startInOrder(const PlaybackSource.library())
        ..addToUpNext(['e'])
        ..playNext(['d']);

      expect(queue.moveToNext(library), 'd');
      expect(queue.moveToNext(library), 'e');
      expect(queue.moveToNext(library), 'b');
    });

    test('goes on in order after the last track of the source, not after "À suivre"', () {
      final queue = startInOrder(
        const PlaybackSource.library(),
        firstFingerprint: 'b',
      )..addToUpNext(['e']);

      expect(queue.moveToNext(library), 'e');
      expect(queue.moveToNext(library), 'c');
    });

    test('jumps to a track, and drops the ones before it', () {
      final queue = startInOrder(const PlaybackSource.library())
        ..addToUpNext(['c', 'd', 'e']);

      expect(queue.jumpToUpNext(1), 'd');
      expect(queue.snapshot.upNextFingerprints, ['e']);
    });

    test('moves and removes its tracks', () {
      final queue = startInOrder(const PlaybackSource.library())
        ..addToUpNext(['c', 'd', 'e'])
        ..moveInUpNext(0, 2);
      expect(queue.snapshot.upNextFingerprints, ['d', 'e', 'c']);

      queue.removeFromUpNext(1);
      expect(queue.snapshot.upNextFingerprints, ['d', 'c']);
    });

    test('forgets the tracks that cannot be played anymore', () {
      final queue = startInOrder(const PlaybackSource.library())
        ..addToUpNext(['b', 'unknown']);

      expect(queue.prepareNext(library), 'b');
      expect(queue.snapshot.upNextFingerprints, ['b']);
    });
  });

  group('previous', () {
    test('goes back to the track played before, and keeps the current one for next', () {
      final queue = startInOrder(const PlaybackSource.library())
        ..moveToNext(library);

      expect(queue.moveToPrevious(library), 'a');
      expect(queue.moveToNext(library), 'b');
    });

    test('returns null when nothing was played before', () {
      final queue = startInOrder(const PlaybackSource.library());

      expect(queue.hasPrevious(library), isFalse);
      expect(queue.moveToPrevious(library), isNull);
    });

    test('goes back through the last hundred tracks drawn at random, then plays them again in '
        'the same order', () {
      const goneBackCount = 100;
      final queue = PlaybackQueue(
        random: Random(4),
      )..start(const PlaybackSource.library(), library, isShuffleEnabled: true);
      final playedFingerprints = [
        queue.currentFingerprint,
        for (var move = 0; move < goneBackCount; move++)
          queue.moveToNext(library),
      ];

      for (final fingerprint in playedFingerprints.reversed.skip(1)) {
        expect(queue.hasPrevious(library), isTrue);
        expect(queue.moveToPrevious(library), fingerprint);
      }
      expect(queue.hasPrevious(library), isFalse);

      for (final fingerprint in playedFingerprints.skip(1)) {
        expect(queue.moveToNext(library), fingerprint);
      }
    });

    test('skips the tracks that cannot be played anymore', () {
      final queue = startInOrder(const PlaybackSource.library())
        ..moveToNext(library)
        ..moveToNext(library);
      final libraryWithoutB = buildTestLibrary([
        buildTestTrack('a', title: 'A'),
        buildTestTrack('c', title: 'C'),
      ]);

      expect(queue.moveToPrevious(libraryWithoutB), 'a');
      expect(queue.hasPrevious(libraryWithoutB), isFalse);
    });

    test('forgets the tracks gone back over when another source starts, not the ones asked for', () {
      final queue = startInOrder(const PlaybackSource.library())
        ..moveToNext(library)
        ..moveToNext(library)
        ..moveToPrevious(library)
        ..moveToPrevious(library)
        ..addToUpNext(['d']);
      expect(queue.snapshot.upNextFingerprints, ['b', 'c', 'd']);

      queue.start(
        const PlaybackSource.playlist('playlist'),
        library,
        firstFingerprint: 'e',
      );

      expect(queue.snapshot.upNextFingerprints, ['d']);
      expect(queue.moveToPrevious(library), 'a');
    });

    test('keeps a track gone back over once the user asked for it', () {
      final queue = startInOrder(const PlaybackSource.library())
        ..moveToNext(library)
        ..moveToPrevious(library)
        ..removeFromUpNext(0)
        ..playNext(['b'])
        ..start(const PlaybackSource.playlist('playlist'), library);

      expect(queue.snapshot.upNextFingerprints, ['b']);
    });
  });

  group('shuffle', () {
    test('keeps the track drawn to follow until it is played', () {
      final queue = PlaybackQueue(
        random: Random(11),
      )..start(const PlaybackSource.library(), library, isShuffleEnabled: true);

      final preparedFingerprint = queue.prepareNext(library);

      expect(queue.prepareNext(library), preparedFingerprint);
      expect(queue.moveToNext(library), preparedFingerprint);
    });

    test('draws only tracks of the source, never the current one', () {
      final queue = PlaybackQueue(random: Random(5))
        ..start(
          const PlaybackSource.playlist('playlist'),
          library,
          isShuffleEnabled: true,
        );

      for (var draw = 0; draw < 200; draw++) {
        final previousFingerprint = queue.currentFingerprint;
        final nextFingerprint = queue.moveToNext(library);

        expect(['c', 'a', 'e'], contains(nextFingerprint));
        expect(nextFingerprint, isNot(previousFingerprint));
      }
    });

    test('keeps a bounded history', () {
      final queue = PlaybackQueue(
        random: Random(9),
      )..start(const PlaybackSource.library(), library, isShuffleEnabled: true);

      for (var draw = 0; draw < Constantes.maximumHistoryLength + 50; draw++) {
        queue.moveToNext(library);
      }

      expect(
        queue.snapshot.historyFingerprints.length,
        Constantes.maximumHistoryLength,
      );
    });
  });
}
