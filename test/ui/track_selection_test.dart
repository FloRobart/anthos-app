import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_selection_bar.dart';
import 'package:anthos_app/ui/library/widgets/library_screen.dart';
import 'package:anthos_app/ui/playlists/widgets/playlist_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_library_storage.dart';
import '../helpers/pump_screen.dart';
import '../helpers/test_library.dart';

const Size _smallPhoneSize = Size(320, 640);
const Size _computerSize = Size(1280, 800);

const String _playlistId = 'playlist';

/// A library of three tracks, and a playlist that already holds the third one.
Future<LibraryStore> _buildStore() async {
  final store = LibraryStore(
    storage: FakeLibraryStorage(
      Future.value(
        StoredLibrary(
          tracks: [
            buildTestTrack('a'),
            buildTestTrack('b', weightLevel: 2),
            buildTestTrack('c'),
          ],
          localFiles: const [],
          playlists: [
            Playlist(id: _playlistId, name: 'Soirée', modifiedAt: testDate),
          ],
          playlistEntries: [
            PlaylistEntry(
              playlistId: _playlistId,
              trackFingerprint: 'c',
              sortPosition: 1,
              modifiedAt: testDate,
            ),
          ],
          syncCursor: 0,
        ),
      ),
    ),
  );

  await store.load();

  /* The files of the device are what makes the tracks playable */
  store.edit((editor) {
    for (final track in [...editor.tracks.values]) {
      editor.putTrack(track.copyWith(localPath: '/music/track.mp3'));
    }
  });
  return store;
}

void main() {
  late LibraryStore store;
  late FakePlaybackController controller;

  PlayableLibrary readLibrary() {
    return PlayableLibrary(snapshot: store.snapshot, canStream: false);
  }

  List<String> readPlaylist(String playlistId) {
    return [
      for (final Track track in readLibrary().tracksOfPlaylist(playlistId))
        track.fingerprint,
    ];
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    Size size = _smallPhoneSize,
  }) async {
    store = await _buildStore();
    controller = FakePlaybackController();
    final library = readLibrary();

    await pumpTestScreen(
      tester,
      screen,
      size: size,
      library: library,
      libraryChanges: store.snapshots.map((_) => readLibrary()),
      store: store,
      currentTrack: library.track('a')!,
      controller: controller,
    );
    await tester.pumpAndSettle();
  }

  /// Selects tracks as the user does: a long press on the first one, then a tap on the others.
  Future<void> select(WidgetTester tester, List<String> fingerprints) async {
    await tester.longPress(find.text('Titre ${fingerprints.first}'));
    await tester.pumpAndSettle();

    for (final fingerprint in fingerprints.skip(1)) {
      await tester.tap(find.text('Titre $fingerprint'));
      await tester.pumpAndSettle();
    }
  }

  for (final size in [_smallPhoneSize, _computerSize]) {
    testWidgets('selects with a long press, then taps, on $size', (
      tester,
    ) async {
      await pumpScreen(tester, const LibraryScreen(), size: size);
      expect(find.byType(TrackSelectionBar), findsNothing);

      await select(tester, ['b', 'a']);

      expect(find.text('2 sélectionnés'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
      expect(find.byType(TrackSelectionBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ends when the last track is taken out', (tester) async {
    await pumpScreen(tester, const LibraryScreen());

    await select(tester, ['a', 'a']);

    expect(find.byType(TrackSelectionBar), findsNothing);
    expect(find.text('Musiques'), findsOneWidget);
  });

  testWidgets('ends with the "back" of the system', (tester) async {
    await pumpScreen(tester, const LibraryScreen());
    await select(tester, ['a']);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(find.byType(TrackSelectionBar), findsNothing);
  });

  testWidgets('adds the tracks to a playlist, in the order of the selection', (
    tester,
  ) async {
    await pumpScreen(tester, const LibraryScreen());
    await select(tester, ['b', 'a']);

    await tester.tap(find.byTooltip('Ajouter à une playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soirée'));
    await tester.pumpAndSettle();

    expect(readPlaylist(_playlistId), ['c', 'b', 'a']);
    expect(find.byType(TrackSelectionBar), findsNothing);
  });

  testWidgets('keeps the selection when no playlist is chosen', (tester) async {
    await pumpScreen(tester, const LibraryScreen());
    await select(tester, ['b', 'a']);

    await tester.tap(find.byTooltip('Ajouter à une playlist'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(readPlaylist(_playlistId), ['c']);
    expect(find.text('2 sélectionnés'), findsOneWidget);
  });

  testWidgets('adds every track to the favourites', (tester) async {
    await pumpScreen(tester, const LibraryScreen());
    await select(tester, ['a']);
    await tester.tap(find.byTooltip('Tout sélectionner'));
    await tester.pumpAndSettle();
    expect(find.text('3 sélectionnés'), findsOneWidget);

    await tester.tap(find.byTooltip('Ajouter aux favoris'));
    await tester.pumpAndSettle();

    expect(readPlaylist(Playlist.favoritesId), ['a', 'b', 'c']);
    expect(find.byType(TrackSelectionBar), findsNothing);
  });

  testWidgets('changes the frequencies several times in a row', (tester) async {
    await pumpScreen(tester, const LibraryScreen());
    await select(tester, ['b', 'a']);

    await tester.tap(find.byTooltip('Plus souvent'));
    await tester.tap(find.byTooltip('Moins souvent'));
    await tester.pumpAndSettle();

    final [increase, decrease] = controller.groupedChanges;
    expect(increase.$1, ['b', 'a']);
    expect(increase.$2, 1);
    expect(decrease.$1, ['b', 'a']);
    expect(decrease.$2, -1);
    expect(find.text('2 sélectionnés'), findsOneWidget);
  });

  testWidgets('removes the tracks from the playlist shown', (tester) async {
    await pumpScreen(
      tester,
      const PlaylistDetailsScreen(playlistId: _playlistId),
    );
    /* The handle that moves a track would be pressed by mistake during a selection */
    expect(find.byIcon(Icons.drag_handle_rounded), findsOneWidget);
    await select(tester, ['c']);
    expect(find.byIcon(Icons.drag_handle_rounded), findsNothing);

    await tester.tap(find.byTooltip('Plus d\'actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer de la playlist'));
    await tester.pumpAndSettle();

    expect(readPlaylist(_playlistId), isEmpty);
    expect(find.byType(TrackSelectionBar), findsNothing);
  });

  testWidgets('hides the tracks once confirmed, which can be undone', (
    tester,
  ) async {
    await pumpScreen(tester, const LibraryScreen());
    await select(tester, ['b', 'a']);

    await tester.tap(find.byTooltip('Plus d\'actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masquer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masquer'));
    await tester.pumpAndSettle();
    expect(readLibrary().tracks.map((track) => track.fingerprint), ['c']);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(readLibrary().tracks, hasLength(3));
  });
}
