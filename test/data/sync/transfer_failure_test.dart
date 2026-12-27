import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_transfers.dart';

void main() {
  final library = buildSyncedLibrary(toSend: ['a', 'b']);

  test('tries the files again after a server out of reach', () async {
    final tracksApiClient = FakeTracksApiClient(errorStatusCode: 502);
    final transferService = await buildTestTransferService(
      library: library,
      tracksApiClient: tracksApiClient,
    );

    await transferService.wakeUp();
    expect(tracksApiClient.receivedFingerprints, ['a']);

    await transferService.wakeUp();
    expect(tracksApiClient.receivedFingerprints, ['a', 'a']);
  });

  test(
    'sets aside a file the server refuses, and sends the next one',
    () async {
      final tracksApiClient = FakeTracksApiClient(errorStatusCode: 415);
      final transferService = await buildTestTransferService(
        library: library,
        tracksApiClient: tracksApiClient,
      );

      await transferService.wakeUp();
      await transferService.wakeUp();

      expect(tracksApiClient.receivedFingerprints, ['a', 'b']);
    },
  );

  test(
    'sets aside a file whose request is invalid, and sends the next one',
    () async {
      final tracksApiClient = FakeTracksApiClient(invalidFingerprints: {'a'});
      final transferService = await buildTestTransferService(
        library: library,
        tracksApiClient: tracksApiClient,
      );

      await transferService.wakeUp();

      expect(tracksApiClient.receivedFingerprints, ['a', 'b']);
      expect(transferService.status.uploads.failedCount, 1);
      expect(transferService.status.uploads.doneCount, 1);
    },
  );
}
