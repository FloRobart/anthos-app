import 'package:anthos_app/data/services/sync/transfer_service.dart';
import 'package:anthos_app/domain/models/sync/transfer_progress.dart';
import 'package:anthos_app/domain/models/sync/transfer_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_transfers.dart';

/// The numbers of the files done and left.
typedef _Numbers = (int done, int left);

void main() {
  test('tells what is done and left before any transfer', () async {
    final transferService = await buildTestTransferService(
      library: buildSyncedLibrary(
        sent: ['a'],
        toSend: ['b', 'c'],
        downloaded: ['d', 'e', 'f'],
        toDownload: ['g'],
      ),
    );

    expect(
      transferService.status,
      const TransferStatus(
        uploads: TransferProgress(doneCount: 1, remainingCount: 2),
        downloads: TransferProgress(doneCount: 3, remainingCount: 1),
      ),
    );
  });

  test('follows the files as they are sent', () async {
    final transferService = await buildTestTransferService(
      library: buildSyncedLibrary(sent: ['a'], toSend: ['b', 'c']),
    );

    final statuses = await _recordDuring(
      transferService,
      transferService.wakeUp,
    );

    expect(_readNumbers(statuses.map((status) => status.uploads)), [
      (1, 2),
      (2, 1),
      (3, 0),
    ]);
    expect(_readTitles(statuses), [null, 'Titre b', 'Titre c', null]);
  });

  test('follows the files as they are downloaded', () async {
    final transferService = await buildTestTransferService(
      library: buildSyncedLibrary(toDownload: ['a', 'b']),
    );

    final statuses = await _recordDuring(
      transferService,
      transferService.wakeUp,
    );

    expect(_readNumbers(statuses.map((status) => status.downloads)), [
      (0, 2),
      (1, 1),
      (2, 0),
    ]);
    expect(_readTitles(statuses), [null, 'Titre a', 'Titre b', null]);
  });

  test('leaves no refused file among the remaining ones', () async {
    final transferService = await buildTestTransferService(
      library: buildSyncedLibrary(sent: ['a'], toSend: ['b', 'c']),
      tracksApiClient: FakeTracksApiClient(errorStatusCode: 415),
    );

    await transferService.wakeUp();

    final uploads = transferService.status.uploads;
    expect(uploads.doneCount, 1);
    expect(uploads.remainingCount, 0);
    expect(uploads.failedCount, 2);
  });

  test('still tells that the server is full once the transfers end', () async {
    final transferService = await buildTestTransferService(
      library: buildSyncedLibrary(toSend: ['a', 'b']),
      tracksApiClient: FakeTracksApiClient(errorStatusCode: 507),
    );

    await transferService.wakeUp();

    final status = transferService.status;
    expect(status.pauseReason, 'Espace du serveur plein');
    expect(status.uploads, const TransferProgress(remainingCount: 2));
  });

  group('on a metered network', () {
    test('tells that the files wait for the Wi-Fi', () async {
      final transferService = await buildTestTransferService(
        library: buildSyncedLibrary(toSend: ['a']),
        networkMetering: FakeNetworkMetering(isMetered: true),
      );

      await transferService.wakeUp();

      final status = transferService.status;
      expect(status.pauseReason, 'En attente d\'un réseau Wi-Fi');
      expect(status.uploads, const TransferProgress(remainingCount: 1));
    });

    test('waits for nothing when every file is transferred', () async {
      final transferService = await buildTestTransferService(
        library: buildSyncedLibrary(sent: ['a'], downloaded: ['b']),
        networkMetering: FakeNetworkMetering(isMetered: true),
      );

      await transferService.wakeUp();

      expect(transferService.status.pauseReason, isNull);
    });

    testWidgets('sends the files soon after the Wi-Fi comes back', (
      tester,
    ) async {
      final networkMetering = FakeNetworkMetering(isMetered: true);
      final transferService = await buildTestTransferService(
        library: buildSyncedLibrary(toSend: ['a']),
        networkMetering: networkMetering,
      );
      await transferService.wakeUp();

      await tester.pump(const Duration(seconds: 30));
      expect(transferService.status.uploads.remainingCount, 1);

      networkMetering.isMetered = false;
      await tester.pump(const Duration(seconds: 30));
      expect(transferService.status.uploads.doneCount, 1);
      expect(transferService.status.pauseReason, isNull);
    });
  });

  test('tells at once that the user turned the uploads off', () async {
    final transferService = await buildTestTransferService(
      library: buildSyncedLibrary(toSend: ['a']),
    );

    final statuses = await _recordDuring(
      transferService,
      () => transferService.settingsRepository.update(
        (settings) => settings.copyWith(isUploadEnabled: false),
      ),
    );

    expect(statuses.first.hasWaitingFiles, isTrue);
    expect(statuses.last.hasWaitingFiles, isFalse);
    expect(statuses.last.uploads.remainingCount, 1);
  });
}

/// Every status told to the user while [action] runs, starting with the one before it.
Future<List<TransferStatus>> _recordDuring(
  TransferService transferService,
  Future<void> Function() action,
) async {
  final statuses = <TransferStatus>[];
  final subscription = transferService.statusChanges.listen(statuses.add);

  await pumpEventQueue();
  await action();
  await pumpEventQueue();
  await subscription.cancel();

  return statuses;
}

List<_Numbers> _readNumbers(Iterable<TransferProgress> progresses) {
  return _withoutRepetitions([
    for (final progress in progresses)
      (progress.doneCount, progress.remainingCount),
  ]);
}

List<String?> _readTitles(List<TransferStatus> statuses) {
  return _withoutRepetitions([
    for (final status in statuses) status.currentTitle,
  ]);
}

List<T> _withoutRepetitions<T>(List<T> values) {
  return [
    for (final (index, value) in values.indexed)
      if (index == 0 || value != values[index - 1]) value,
  ];
}
