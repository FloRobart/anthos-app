import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/ui/albums/widgets/album_details_screen.dart';
import 'package:anthos_app/ui/albums/widgets/albums_screen.dart';
import 'package:anthos_app/ui/artists/widgets/artist_details_screen.dart';
import 'package:anthos_app/ui/artists/widgets/artists_screen.dart';
import 'package:anthos_app/ui/library/widgets/library_screen.dart';
import 'package:anthos_app/ui/player/widgets/now_playing_screen.dart';
import 'package:anthos_app/ui/playlists/widgets/playlist_details_screen.dart';
import 'package:anthos_app/ui/playlists/widgets/playlists_screen.dart';
import 'package:anthos_app/ui/queue/widgets/queue_screen.dart';
import 'package:anthos_app/ui/settings/widgets/failed_transfers_screen.dart';
import 'package:anthos_app/ui/settings/widgets/hidden_tracks_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_screen.dart';
import '../helpers/test_library.dart';

/* Builds every screen with a library in memory, on a phone and on a computer: a screen that
   throws, or whose content overflows, fails the test */

const Size _phoneSize = Size(390, 844);
const Size _computerSize = Size(1280, 800);

final Playlist _favorites = Playlist(
  id: Playlist.favoritesId,
  name: Playlist.favoritesName,
  isFavorites: true,
  modifiedAt: testDate,
);
final Playlist _playlist = Playlist(
  id: 'playlist',
  name: 'Une playlist au nom assez long pour devoir être coupé',
  modifiedAt: testDate,
);

PlayableLibrary _buildLibrary() {
  final tracks = [
    for (var index = 0; index < 30; index++)
      buildTestTrack(
        'track$index',
        title:
            'Titre numéro $index, avec un nom très long pour les petits écrans',
        artist: 'Artiste ${index % 3}',
        album: 'Album ${index % 4}',
        trackNumber: index ~/ 4 + 1,
        weightLevel: index % 7 - 3,
      ),
    buildTestTrack('hidden', title: 'Titre masqué', isDeleted: true),
  ];

  return buildTestLibrary(
    tracks,
    playlists: {
      _favorites: [],
      _playlist: ['track3', 'track1', 'track2'],
    },
  );
}

void main() {
  final library = _buildLibrary();
  final currentTrack = library.tracks.first;

  final screens = <String, Widget Function()>{
    'library': () => const LibraryScreen(),
    'albums': () => const AlbumsScreen(),
    'album': () => AlbumDetailsScreen(albumKey: library.albums.first.key),
    'missing album': () => const AlbumDetailsScreen(albumKey: 'missing'),
    'artists': () => const ArtistsScreen(),
    'artist': () => ArtistDetailsScreen(artistKey: library.artists.first.key),
    'playlists': () => const PlaylistsScreen(),
    'playlist': () => PlaylistDetailsScreen(playlistId: _playlist.id),
    'empty favourites': () =>
        const PlaylistDetailsScreen(playlistId: Playlist.favoritesId),
    'player': () => const NowPlayingScreen(),
    'queue': () => const QueueScreen(),
    'hidden tracks': () => const HiddenTracksScreen(),
    'no failed transfer': () => const FailedTransfersScreen(),
  };

  for (final MapEntry(key: name, value: buildScreen) in screens.entries) {
    testWidgets('shows the $name screen on a phone', (tester) async {
      await pumpTestScreen(
        tester,
        buildScreen(),
        size: _phoneSize,
        library: library,
        currentTrack: currentTrack,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the $name screen on a computer', (tester) async {
      await pumpTestScreen(
        tester,
        buildScreen(),
        size: _computerSize,
        library: library,
        currentTrack: currentTrack,
      );

      expect(tester.takeException(), isNull);
    });
  }
}
