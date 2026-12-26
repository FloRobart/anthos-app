import 'dart:async';

import 'package:anthos_app/data/services/audio/ordered_audio_service_platform.dart';
import 'package:audio_service_platform_interface/audio_service_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_playback.dart';

const MethodChannel _audioServiceChannel = MethodChannel(
  'com.ryanheise.audio_service.handler.methods',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// The titles Android received, the latest last, and its answer to each of them.
  late List<String> receivedTitles;
  late Map<String, Completer<void>> answers;

  setUp(() {
    receivedTitles = [];
    answers = {'Rivière': Completer(), 'Midi pile': Completer()};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_audioServiceChannel, (call) async {
          final title = call.arguments['mediaItem']['title'] as String;
          receivedTitles.add(title);
          await answers[title]!.future;
          return null;
        });
  });

  test(
    'waits for the answer of Android before it sends the next version',
    () async {
      final platform = OrderedAudioServicePlatform();

      unawaited(platform.setMediaItem(_buildRequest('Rivière')));
      unawaited(platform.setMediaItem(_buildRequest('Midi pile')));
      await letPendingWorkRun();
      expect(receivedTitles, ['Rivière']);

      answers['Rivière']!.complete();
      await letPendingWorkRun();
      expect(receivedTitles, ['Rivière', 'Midi pile']);
    },
  );

  test('sends the next version even when Android refused one', () async {
    final platform = OrderedAudioServicePlatform();

    final refusedItem = platform.setMediaItem(_buildRequest('Rivière'));
    unawaited(platform.setMediaItem(_buildRequest('Midi pile')));
    answers['Rivière']!.completeError(PlatformException(code: 'refused'));

    await expectLater(refusedItem, throwsA(isA<PlatformException>()));
    await letPendingWorkRun();
    expect(receivedTitles, ['Rivière', 'Midi pile']);
  });
}

SetMediaItemRequest _buildRequest(String title) {
  return SetMediaItemRequest(
    mediaItem: MediaItemMessage(id: title, title: title),
  );
}
