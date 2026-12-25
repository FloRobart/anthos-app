import 'dart:typed_data';

import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/data/services/audio/playback_controller.dart';
import 'package:anthos_app/data/services/audio/playback_engine.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/playback/sleep_timer_state.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/settings/app_settings.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/playback/playback_queue.dart';
import 'package:anthos_app/ui/albums/widgets/album_details_screen.dart';
import 'package:anthos_app/ui/albums/widgets/albums_screen.dart';
import 'package:anthos_app/ui/artists/widgets/artist_details_screen.dart';
import 'package:anthos_app/ui/artists/widgets/artists_screen.dart';
import 'package:anthos_app/ui/core/themes/app_theme.dart';
import 'package:anthos_app/ui/core/view_models/followed_value.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:anthos_app/ui/library/view_models/library_permission_viewmodel.dart';
import 'package:anthos_app/ui/library/widgets/library_screen.dart';
import 'package:anthos_app/ui/player/widgets/now_playing_screen.dart';
import 'package:anthos_app/ui/playlists/widgets/playlist_details_screen.dart';
import 'package:anthos_app/ui/playlists/widgets/playlists_screen.dart';
import 'package:anthos_app/ui/queue/widgets/queue_screen.dart';
import 'package:anthos_app/ui/settings/widgets/hidden_tracks_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_library.dart';

/* Builds every screen with a library in memory, on a phone and on a computer: a screen that
   throws, or whose content overflows, fails the test */

const Size _phoneSize = Size(390, 844);
const Size _computerSize = Size(1280, 800);

/// Every cover is known to be missing: the screens show their placeholder without loading.
class _FakeCoverRepository implements CoverRepository {
  @override
  Uint8List? readCachedCover(Track track, CoverSize size) => Uint8List(0);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

class _FakePlaybackEngine implements PlaybackEngine {
  @override
  Stream<Duration> get positionChanges => const Stream.empty();

  @override
  Duration? get duration => const Duration(minutes: 3);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

/// The commands the screens hand to their buttons, which do nothing here.
class _FakePlaybackController implements PlaybackController {
  @override
  final PlaybackEngine engine = _FakePlaybackEngine();

  @override
  final PlaybackQueue queue = PlaybackQueue();

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> skipToNext() async {}

  @override
  Future<void> skipToPrevious() async {}

  @override
  void setShuffleEnabled(bool isShuffleEnabled) {}

  @override
  void setRepeatMode(PlaybackRepeatMode repeatMode) {}

  @override
  void clearUpNext() {}

  @override
  void moveInUpNext(int oldIndex, int newIndex) {}

  @override
  void removeFromUpNext(int index) {}

  @override
  Future<void> jumpToUpNext(int index) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

/// A provider that always gives [value].
FollowedValueNotifier<T> _fixed<T>(T value) {
  return FollowedValueNotifier<T>(
    readCurrent: (_) => value,
    readChanges: (_) => const Stream.empty(),
  );
}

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

  Future<void> pumpScreen(WidgetTester tester, Widget screen, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playableLibraryProvider.overrideWith(() => _fixed(library)),
          appSettingsProvider.overrideWith(() => _fixed(const AppSettings())),
          scanProgressProvider.overrideWith(() => _fixed(null)),
          currentTrackProvider.overrideWith(() => _fixed(currentTrack)),
          isPlayingProvider.overrideWith(() => _fixed(true)),
          sleepTimerStateProvider.overrideWith(
            () => _fixed(const SleepTimerState.off()),
          ),
          queueSnapshotProvider.overrideWith(
            () => _fixed(
              QueueSnapshot(
                currentFingerprint: currentTrack.fingerprint,
                upNextFingerprints: const ['track5', 'unknown', 'track6'],
                nextSourceFingerprint: 'track9',
              ),
            ),
          ),
          isAudioPermissionMissingProvider.overrideWith((ref) async => true),
          coverRepositoryProvider.overrideWithValue(_FakeCoverRepository()),
          playbackControllerProvider.overrideWithValue(
            _FakePlaybackController(),
          ),
        ],
        child: MaterialApp(theme: AppTheme.build(), home: screen),
      ),
    );
    await tester.pump();
  }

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
  };

  for (final MapEntry(key: name, value: buildScreen) in screens.entries) {
    testWidgets('shows the $name screen on a phone', (tester) async {
      await pumpScreen(tester, buildScreen(), _phoneSize);

      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the $name screen on a computer', (tester) async {
      await pumpScreen(tester, buildScreen(), _computerSize);

      expect(tester.takeException(), isNull);
    });
  }
}
