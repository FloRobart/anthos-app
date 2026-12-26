import 'dart:async';

import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/data/services/audio/anthos_audio_handler.dart';
import 'package:anthos_app/data/services/audio/playback_controls.dart';
import 'package:anthos_app/data/services/audio/playback_session_storage.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_library_storage.dart';
import '../../helpers/fake_playback.dart';

/* The playback as Android sees it: the commands and the texts of the notification and of the widget */

const MethodChannel _androidChannel = MethodChannel(
  'fr.florobart.anthos/android',
);

/* Longer than the time during which the notification answers to a press */
const Duration _afterFeedback = Duration(seconds: 3);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// What the application sent to the widget, the latest last.
  late List<Map<Object?, Object?>> widgetUpdates;

  setUp(() {
    widgetUpdates = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_androidChannel, (call) async {
          widgetUpdates.add(call.arguments as Map<Object?, Object?>);
          return null;
        });
  });

  /// The playback of a library whose reading ends with [storedLibrary]: "b" is the current track,
  /// "a" was played before.
  Future<AnthosAudioHandler> buildHandler(
    Future<StoredLibrary> storedLibrary, {
    Map<String, Uint8List> covers = const {},
  }) async {
    final store = LibraryStore(storage: FakeLibraryStorage(storedLibrary));
    unawaited(store.load());
    final sessionStorage = await buildSessionStorage(
      const PlaybackSession(
        queue: QueueSnapshot(
          currentFingerprint: 'b',
          historyFingerprints: ['a'],
        ),
        position: Duration.zero,
      ),
    );
    final controller = buildTestPlaybackController(
      store: store,
      engine: FakePlaybackEngine(),
      sessionStorage: sessionStorage,
    );
    addTearDown(controller.dispose);

    return AnthosAudioHandler(
      controller: controller,
      coverRepository: _FakeCoverRepository(covers),
      libraryReader: controller.libraryReader,
      settingsRepository: SettingsRepository(
        preferences: await SharedPreferences.getInstance(),
      ),
    );
  }

  test('counts a press on "+" that starts the application, before the library is read', () async {
    final storedLibrary = Completer<StoredLibrary>();
    final handler = await buildHandler(storedLibrary.future);

    final command = handler.customAction(FrequencyActions.up);
    await letPendingWorkRun();
    expect(widgetUpdates, isEmpty);

    storedLibrary.complete(buildStoredLibrary(['a', 'b']));
    await command;
    await letPendingWorkRun();

    expect(handler.controller.currentTrack?.weightLevel, 1);
    expect(widgetUpdates.last['frequencyLevel'], '+1');
  });

  testWidgets(
    'answers to a press on "+" in the notification, then shows the title again',
    (tester) async {
      final handler = await buildHandler(
        Future.value(buildStoredLibrary(['a', 'b'])),
      );
      await tester.pump();

      unawaited(handler.customAction(FrequencyActions.up));
      await tester.pump();

      expect(
        handler.mediaItem.value?.displayTitle,
        startsWith('Fréquence +1 · '),
      );
      expect(handler.mediaItem.value?.title, 'Titre b');
      expect(_readIcons(handler), contains('drawable/ic_frequency_up_lit'));

      await tester.pump(_afterFeedback);

      expect(handler.mediaItem.value?.displayTitle, isNull);
      expect(handler.mediaItem.value?.displaySubtitle, isNull);
      expect(_readIcons(handler), contains('drawable/ic_frequency_up'));
    },
  );

  testWidgets(
    'shows the title of the next track at once, even just after a press',
    (tester) async {
      final handler = await buildHandler(
        Future.value(buildStoredLibrary(['a', 'b'])),
      );
      await tester.pump();

      unawaited(handler.customAction(FrequencyActions.down));
      await tester.pump();
      unawaited(handler.skipToPrevious());
      await tester.pump();

      expect(handler.mediaItem.value?.title, 'Titre a');
      expect(handler.mediaItem.value?.displayTitle, isNull);
      expect(_readIcons(handler), contains('drawable/ic_frequency_down'));

      /* Lets the last timers of the playback end */
      await tester.pump(_afterFeedback);
    },
  );

  test(
    'tells the widget whether a track was played before the current one',
    () async {
      final handler = await buildHandler(
        Future.value(buildStoredLibrary(['a', 'b'])),
      );
      await handler.controller.ready;
      await letPendingWorkRun();
      expect(widgetUpdates.last['trackKey'], 'b');
      expect(widgetUpdates.last['hasPrevious'], isTrue);

      await handler.skipToPrevious();
      await letPendingWorkRun();
      expect(widgetUpdates.last['trackKey'], 'a');
      expect(widgetUpdates.last['hasPrevious'], isFalse);
    },
  );

  test(
    'gives the title and the cover of the next track to the widget together',
    () async {
      final coverOfA = Uint8List.fromList([4, 5, 6]);
      final handler = await buildHandler(
        Future.value(buildStoredLibrary(['a', 'b'])),
        covers: {'a': coverOfA},
      );
      await handler.controller.ready;
      await letPendingWorkRun();

      await handler.skipToNext();
      await letPendingWorkRun();

      final firstUpdateOfA = widgetUpdates.firstWhere(
        (update) => update['trackKey'] == 'a',
      );
      expect(firstUpdateOfA['cover'], coverOfA);
    },
  );

  test('gives each cover to the widget once', () async {
    final coverOfB = Uint8List.fromList([1, 2, 3]);
    final handler = await buildHandler(
      Future.value(buildStoredLibrary(['a', 'b'])),
      covers: {'b': coverOfB},
    );
    await handler.controller.ready;
    await letPendingWorkRun();
    await handler.customAction(FrequencyActions.up);
    await letPendingWorkRun();
    await handler.skipToPrevious();
    await letPendingWorkRun();

    final updatesWithCover = widgetUpdates.where(
      (update) => update['cover'] != null,
    );
    expect(updatesWithCover.single['trackKey'], 'b');
    expect(updatesWithCover.single['cover'], coverOfB);
  });

  test('shows previous, play and next in the small notification of the older Androids', () {
    /* These versions only put the usual buttons in the notification, not "−" and "+" */
    final usualControls = PlaybackControls.build(isPlaying: true)
        .where((control) => control.customAction == null)
        .toList();

    expect(
      [
        for (final index in PlaybackControls.compactIndices)
          usualControls[index].label,
      ],
      ['Previous', 'Pause', 'Next'],
    );
  });
}

List<String> _readIcons(AnthosAudioHandler handler) {
  return [
    for (final control in handler.playbackState.value.controls)
      control.androidIcon,
  ];
}

/// Gives the covers of the test, as if they had been read from the files.
class _FakeCoverRepository implements CoverRepository {
  _FakeCoverRepository(this._covers);

  final Map<String, Uint8List> _covers;
  final Set<String> _readFingerprints = {};

  @override
  Uint8List? readCachedCover(Track track, CoverSize size) {
    if (!_readFingerprints.contains(track.fingerprint)) return null;

    return _covers[track.fingerprint] ?? Uint8List(0);
  }

  @override
  Future<Uint8List?> loadCover(
    Track track,
    CoverSize size, {
    required bool canStream,
  }) async {
    _readFingerprints.add(track.fingerprint);
    return _covers[track.fingerprint];
  }

  @override
  Future<Uri?> buildArtUri(Track track, {required bool canStream}) async {
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}
