import 'package:anthos_app/domain/models/sync/failed_transfer.dart';
import 'package:anthos_app/domain/models/sync/transfer_progress.dart';
import 'package:anthos_app/domain/models/sync/transfer_status.dart';
import 'package:anthos_app/ui/settings/widgets/transfer_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_screen.dart';
import '../helpers/test_library.dart';

const Size _phoneSize = Size(390, 844);
const Size _smallPhoneSize = Size(320, 640);

void main() {
  final track = buildTestTrack('track');

  Future<void> pumpTransferTile(
    WidgetTester tester,
    TransferStatus status, {
    Size size = _phoneSize,
  }) {
    return pumpTestScreen(
      tester,
      const Scaffold(body: SingleChildScrollView(child: TransferTile())),
      size: size,
      library: buildTestLibrary([track]),
      currentTrack: track,
      transferStatus: status,
    );
  }

  testWidgets('shows what is done and left during an upload', (tester) async {
    await pumpTransferTile(
      tester,
      const TransferStatus(
        uploads: TransferProgress(doneCount: 253, remainingCount: 747),
        downloads: TransferProgress(doneCount: 1, remainingCount: 1),
        currentTitle: 'Lilas',
        isCurrentUpload: true,
      ),
    );

    expect(find.textContaining('Envoi de'), findsOneWidget);
    expect(find.text('253 musiques envoyées'), findsOneWidget);
    expect(find.text('747 restantes'), findsOneWidget);
    expect(find.text('1 musique téléchargée'), findsOneWidget);
    expect(find.text('1 restante'), findsOneWidget);

    final bars = tester.widgetList<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bars.map((bar) => bar.value), [0.253, 0.5]);
  });

  testWidgets('tells that everything is transferred', (tester) async {
    await pumpTransferTile(
      tester,
      const TransferStatus(uploads: TransferProgress(doneCount: 12)),
    );

    expect(find.text('Toutes les musiques sont à jour'), findsOneWidget);
    expect(find.text('12 musiques envoyées'), findsOneWidget);
    expect(find.text('0 restante'), findsOneWidget);
    expect(find.text('Aucune musique à télécharger'), findsOneWidget);
    expect(find.text('Voir les musiques en échec'), findsNothing);
  });

  testWidgets('tells why the files wait', (tester) async {
    await pumpTransferTile(
      tester,
      const TransferStatus(
        uploads: TransferProgress(remainingCount: 3),
        pauseReason: 'En attente d\'un réseau Wi-Fi',
      ),
    );

    expect(find.text('En attente d\'un réseau Wi-Fi'), findsOneWidget);
  });

  testWidgets('does not pretend to be up to date without network', (
    tester,
  ) async {
    await pumpTransferTile(
      tester,
      const TransferStatus(downloads: TransferProgress(remainingCount: 3)),
    );

    expect(find.text('En attente du serveur'), findsOneWidget);
    expect(find.text('Toutes les musiques sont à jour'), findsNothing);
  });

  testWidgets('tells the files refused, and the transfers turned off', (
    tester,
  ) async {
    await pumpTransferTile(
      tester,
      TransferStatus(
        uploads: TransferProgress(
          doneCount: 5,
          failedTransfers: _buildFailedTransfers(2),
        ),
        downloads: const TransferProgress(isEnabled: false, remainingCount: 4),
      ),
    );

    expect(find.text('Aucun transfert en cours'), findsOneWidget);
    expect(find.text('2 n\'ont pas pu être envoyées'), findsOneWidget);
    expect(find.text('Téléchargement désactivé'), findsOneWidget);
    expect(find.text('Voir les musiques en échec'), findsOneWidget);
  });

  testWidgets('fits a small phone with the largest texts', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpTransferTile(
      tester,
      TransferStatus(
        uploads: TransferProgress(
          doneCount: 12345,
          remainingCount: 67890,
          failedTransfers: _buildFailedTransfers(123),
        ),
        downloads: const TransferProgress(
          isEnabled: false,
          doneCount: 12345,
          remainingCount: 67890,
        ),
        currentTitle: 'Un titre au nom beaucoup trop long pour cette ligne',
      ),
      size: _smallPhoneSize,
    );

    expect(tester.takeException(), isNull);
  });
}

List<FailedTransfer> _buildFailedTransfers(int count) {
  return [
    for (var index = 0; index < count; index++)
      FailedTransfer(
        track: buildTestTrack('failed$index'),
        failure: TransferFailure.refused,
      ),
  ];
}
