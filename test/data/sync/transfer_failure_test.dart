import 'package:anthos_app/domain/models/sync/failed_transfer.dart';
import 'package:anthos_app/domain/models/sync/transfer_progress.dart';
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

  group('tells which download failed, and why:', () {
    final libraryToDownload = buildSyncedLibrary(toDownload: ['a', 'b']);

    test('a file received damaged', () async {
      final transferService = await buildTestTransferService(
        library: libraryToDownload,
        damagedFingerprints: {'b'},
      );

      await transferService.wakeUp();

      final downloads = transferService.status.downloads;
      expect(_readFailures(downloads), {'b': TransferFailure.damaged});
      expect(downloads.doneCount, 1);
    });

    const failureByStatusCode = {
      404: TransferFailure.missingOnServer,
      400: TransferFailure.refused,
      500: TransferFailure.serverError,
    };
    for (final MapEntry(key: statusCode, value: failure)
        in failureByStatusCode.entries) {
      test('an answer $statusCode of the server', () async {
        final transferService = await buildTestTransferService(
          library: libraryToDownload,
          downloadErrorStatusCode: statusCode,
        );

        await transferService.wakeUp();

        expect(_readFailures(transferService.status.downloads), {
          'a': failure,
          'b': failure,
        });
      });
    }
  });

  group('tells which upload failed, and why:', () {
    test('a file that is not on the device anymore', () async {
      final transferService = await buildTestTransferService(
        library: library,
        missingFingerprints: {'a'},
      );

      await transferService.wakeUp();

      expect(_readFailures(transferService.status.uploads), {
        'a': TransferFailure.missingOnDevice,
      });
    });

    test('a request that cannot be written', () async {
      final transferService = await buildTestTransferService(
        library: library,
        tracksApiClient: FakeTracksApiClient(invalidFingerprints: {'a'}),
      );

      await transferService.wakeUp();

      expect(_readFailures(transferService.status.uploads), {
        'a': TransferFailure.invalidRequest,
      });
    });

    const failureByStatusCode = {
      /* The track itself is unknown here: its file is not the one missing */
      404: TransferFailure.refused,
      413: TransferFailure.tooLarge,
      415: TransferFailure.refused,
      500: TransferFailure.serverError,
    };
    for (final MapEntry(key: statusCode, value: failure)
        in failureByStatusCode.entries) {
      test('an answer $statusCode of the server', () async {
        final transferService = await buildTestTransferService(
          library: library,
          tracksApiClient: FakeTracksApiClient(errorStatusCode: statusCode),
        );

        await transferService.wakeUp();

        expect(_readFailures(transferService.status.uploads), {
          'a': failure,
          'b': failure,
        });
      });
    }
  });

  test('forgets the failures after a logout', () async {
    final transferService = await buildTestTransferService(
      library: library,
      tracksApiClient: FakeTracksApiClient(errorStatusCode: 415),
    );
    await transferService.wakeUp();
    expect(transferService.status.failedCount, 2);

    transferService.stop();

    expect(transferService.status.failedCount, 0);
  });
}

/// The reason of each failure, by fingerprint.
Map<String, TransferFailure> _readFailures(TransferProgress progress) {
  return {
    for (final failedTransfer in progress.failedTransfers)
      failedTransfer.track.fingerprint: failedTransfer.failure,
  };
}
