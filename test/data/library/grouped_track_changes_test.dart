import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/library/playlist_repository.dart';
import 'package:anthos_app/data/repositories/library/track_repository.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_library_storage.dart';
import '../../helpers/test_library.dart';

void main() {
  late LibraryStore store;
  late TrackRepository trackRepository;
  late PlaylistRepository playlistRepository;

  setUp(() async {
    store = LibraryStore(
      storage: FakeLibraryStorage(
        Future.value(
          StoredLibrary(
            tracks: [
              buildTestTrack('first'),
              buildTestTrack('second', weightLevel: 3),
              buildTestTrack('loudest', weightLevel: WeightLevel.maximum),
            ],
            localFiles: const [],
            playlists: const [],
            playlistEntries: const [],
            syncCursor: 0,
          ),
        ),
      ),
    );
    await store.load();

    trackRepository = TrackRepository(store: store);
    playlistRepository = PlaylistRepository(store: store);
  });

  Set<String> readFavorites() {
    return {
      for (final entry
          in store.snapshot.entriesByPlaylistId[Playlist.favoritesId]!.values)
        if (!entry.isDeleted) entry.trackFingerprint,
    };
  }

  test('changes each frequency from its own level, within the bounds', () {
    final changedTracks = trackRepository.changeWeights([
      'first',
      'unknown',
      'second',
      'loudest',
    ], 1);

    expect(
      {for (final track in changedTracks) track.fingerprint: track.weightLevel},
      {'first': 1, 'second': 4, 'loudest': WeightLevel.maximum},
    );
    expect(store.snapshot.tracksByFingerprint['second']!.weightLevel, 4);
    expect(store.snapshot.tracksByFingerprint['loudest']!.localRevision, 0);
  });

  test('shows the library once for a change of several tracks', () async {
    var shownCount = 0;
    final subscription = store.snapshots.skip(1).listen((_) => shownCount++);
    addTearDown(subscription.cancel);

    trackRepository.changeWeights(['first', 'second'], 1);
    await pumpEventQueue();

    expect(shownCount, 1);
  });

  test('adds tracks to the favourites, then removes some of them', () {
    playlistRepository.setFavorite(['first', 'second'], isFavorite: true);
    expect(readFavorites(), {'first', 'second'});

    playlistRepository.setFavorite(['first', 'unknown'], isFavorite: false);
    expect(readFavorites(), {'second'});
  });

  test('hides tracks, then shows them again', () {
    bool isHidden(String fingerprint) {
      return store.snapshot.tracksByFingerprint[fingerprint]!.isDeleted;
    }

    trackRepository.setHidden(['first', 'second'], isHidden: true);
    expect(isHidden('first'), isTrue);
    expect(isHidden('second'), isTrue);
    expect(isHidden('loudest'), isFalse);

    trackRepository.setHidden(['first', 'second'], isHidden: false);
    expect(isHidden('first'), isFalse);
    expect(isHidden('second'), isFalse);
  });
}
