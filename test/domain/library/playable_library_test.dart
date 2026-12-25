import 'package:anthos_app/domain/models/library/track_order_cache.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/tracks/track_sort.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_library.dart';

void main() {
  group('PlayableLibrary', () {
    test('leaves out the hidden tracks, and the tracks of the server without session', () {
      final library = buildTestLibrary([
        buildTestTrack('local'),
        buildTestTrack('hidden', isDeleted: true),
        buildTestTrack('remote', localPath: null, isUploaded: true),
      ]);

      expect(library.tracks.map((track) => track.fingerprint), ['local']);
      expect(library.hiddenTracks.map((track) => track.fingerprint), [
        'hidden',
      ]);
    });

    test('plays the tracks of the server once logged in', () {
      final library = buildTestLibrary([
        buildTestTrack('remote', localPath: null, isUploaded: true),
      ], canStream: true);

      expect(library.playableTrack('remote'), isNotNull);
    });

    test('groups the tracks by album, in the order of their numbers', () {
      final library = buildTestLibrary([
        buildTestTrack(
          'second',
          album: 'Album',
          artist: 'Artiste',
          trackNumber: 2,
        ),
        buildTestTrack(
          'first',
          album: 'Album',
          artist: 'Artiste',
          trackNumber: 1,
        ),
      ]);

      final album = library.albums.single;
      expect(album.tracks.map((track) => track.fingerprint), [
        'first',
        'second',
      ]);
      expect(
        library
            .tracksOfSource(PlaybackSource.album(album.key))
            .map((track) => track.fingerprint),
        ['first', 'second'],
      );
    });

    test(
      'finds a track by its title, its artist or its album, without accents',
      () {
        final library = buildTestLibrary([
          buildTestTrack('a', title: 'Été indien', artist: 'Joe'),
          buildTestTrack('b', title: 'Hiver', artist: 'Élodie'),
        ]);

        expect(
          library
              .searchTracks('ete', TrackSort.title)
              .map((track) => track.fingerprint),
          ['a'],
        );
        expect(
          library
              .searchTracks('elo', TrackSort.title)
              .map((track) => track.fingerprint),
          ['b'],
        );
      },
    );

    test('knows the favourites', () {
      final favorites = Playlist(
        id: Playlist.favoritesId,
        name: Playlist.favoritesName,
        isFavorites: true,
        modifiedAt: testDate,
      );
      final library = buildTestLibrary(
        [buildTestTrack('a'), buildTestTrack('b')],
        playlists: {
          favorites: ['b'],
        },
      );

      expect(library.isFavorite('b'), isTrue);
      expect(library.isFavorite('a'), isFalse);
    });
  });

  group('TrackOrderCache', () {
    test(
      'keeps the order when only the frequency changed, with the new tracks',
      () {
        final cache = TrackOrderCache();
        final tracks = [
          buildTestTrack('b', title: 'B'),
          buildTestTrack('a', title: 'A'),
        ];
        cache.sort(tracks, TrackSort.title);

        final changedTracks = [tracks[0].copyWith(weightLevel: 5), tracks[1]];
        final sortedTracks = cache.sort(changedTracks, TrackSort.title);

        expect(sortedTracks.map((track) => track.fingerprint), ['a', 'b']);
        expect(sortedTracks[1].weightLevel, 5);
      },
    );

    test('sorts again when what the sort compares changed', () {
      final cache = TrackOrderCache();
      final tracks = [
        buildTestTrack('a', title: 'A'),
        buildTestTrack('b', title: 'B'),
      ];
      cache.sort(tracks, TrackSort.title);

      final renamedTracks = [tracks[0].copyWith(title: 'Z'), tracks[1]];

      expect(
        cache
            .sort(renamedTracks, TrackSort.title)
            .map((track) => track.fingerprint),
        ['b', 'a'],
      );
    });
  });
}
