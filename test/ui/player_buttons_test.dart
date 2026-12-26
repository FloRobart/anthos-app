import 'dart:async';

import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/ui/core/ui/tracks/frequency_panel.dart';
import 'package:anthos_app/ui/player/widgets/mini_player.dart';
import 'package:anthos_app/ui/player/widgets/skip_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_screen.dart';
import '../helpers/test_library.dart';

const Size _phoneSize = Size(390, 844);
const Size _smallPhoneSize = Size(320, 640);

PlayableLibrary _buildLibrary({int weightLevel = 0}) {
  return buildTestLibrary([
    buildTestTrack(
      'current',
      title: 'Un titre au nom beaucoup trop long pour le petit lecteur',
      artist: 'Un artiste au nom beaucoup trop long lui aussi',
      weightLevel: weightLevel,
    ),
    buildTestTrack('previous'),
  ]);
}

void main() {
  final library = _buildLibrary();
  final currentTrack = library.track('current')!;

  group('previous button of the mini player', () {
    Future<void> pumpMiniPlayer(
      WidgetTester tester,
      FakePlaybackController controller,
    ) {
      return pumpTestScreen(
        tester,
        const Scaffold(bottomNavigationBar: MiniPlayer()),
        size: _smallPhoneSize,
        library: library,
        currentTrack: currentTrack,
        controller: controller,
      );
    }

    testWidgets('goes back to the track played before', (tester) async {
      final controller = FakePlaybackController();
      controller.queue.restore(
        const QueueSnapshot(
          currentFingerprint: 'current',
          historyFingerprints: ['previous'],
        ),
      );
      await pumpMiniPlayer(tester, controller);

      await tester.tap(find.byTooltip('Titre précédent'));

      expect(controller.skipToPreviousCount, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('is greyed out when nothing was played before', (tester) async {
      final controller = FakePlaybackController();
      await pumpMiniPlayer(tester, controller);

      await tester.tap(find.byTooltip('Titre précédent'));

      expect(controller.skipToPreviousCount, 0);
      final button = tester.widget<IconButton>(
        find.descendant(
          of: find.byType(SkipPreviousButton),
          matching: find.byType(IconButton),
        ),
      );
      expect(button.onPressed, isNull);
    });
  });

  group('frequency panel', () {
    /// How much bigger than usual the frequency is shown.
    double readLevelScale(WidgetTester tester) {
      final transform = tester.widget<Transform>(
        find.ancestor(
          of: find.textContaining('Fréquence'),
          matching: find.byType(Transform),
        ),
      );
      return transform.transform.getMaxScaleOnAxis();
    }

    testWidgets('makes the frequency swell at each press, then rest again', (
      tester,
    ) async {
      final libraries = StreamController<PlayableLibrary>();
      addTearDown(libraries.close);
      var weightLevel = 0;
      final controller = FakePlaybackController()
        ..onFrequencyChanged = (levelChange) {
          weightLevel += levelChange;
          libraries.add(_buildLibrary(weightLevel: weightLevel));
        };
      await pumpTestScreen(
        tester,
        Scaffold(body: FrequencyPanel(track: currentTrack)),
        size: _phoneSize,
        library: library,
        libraryChanges: libraries.stream,
        currentTrack: currentTrack,
        controller: controller,
      );
      expect(readLevelScale(tester), 1);

      for (final expectedLevel in ['+1', '+2']) {
        await tester.tap(find.byTooltip('Plus souvent'));
        await tester.pump();
        await tester.pump();

        expect(find.text('Fréquence $expectedLevel'), findsOneWidget);
        expect(readLevelScale(tester), greaterThan(1.2));
      }

      await tester.pumpAndSettle();
      expect(readLevelScale(tester), 1);
    });
  });
}
