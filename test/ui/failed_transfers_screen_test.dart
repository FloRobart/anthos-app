import 'package:anthos_app/domain/models/sync/failed_transfer.dart';
import 'package:anthos_app/domain/models/sync/transfer_progress.dart';
import 'package:anthos_app/domain/models/sync/transfer_status.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/settings/widgets/failed_transfers_screen.dart';
import 'package:anthos_app/ui/settings/widgets/transfer_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/pump_screen.dart';
import '../helpers/test_library.dart';

const Size _phoneSize = Size(390, 844);
const Size _smallPhoneSize = Size(320, 640);

void main() {
  final violet = buildTestTrack(
    'violet',
    title: 'Violette',
    artist: 'Flora',
    album: 'Jardin',
  );
  final lilac = buildTestTrack('lilac', title: 'Lilas', artist: 'Flora');
  final rose = buildTestTrack('rose', title: 'Rose');

  final status = TransferStatus(
    downloads: TransferProgress(
      doneCount: 778,
      failedTransfers: [
        FailedTransfer(track: violet, failure: TransferFailure.damaged),
        FailedTransfer(track: lilac, failure: TransferFailure.missingOnServer),
      ],
    ),
    uploads: TransferProgress(
      failedTransfers: [
        FailedTransfer(track: rose, failure: TransferFailure.tooLarge),
      ],
    ),
  );

  Future<void> pumpWithStatus(
    WidgetTester tester,
    Widget screen,
    TransferStatus status, {
    Size size = _phoneSize,
  }) {
    return pumpTestScreen(
      tester,
      screen,
      size: size,
      library: buildTestLibrary([violet, lilac, rose]),
      currentTrack: violet,
      transferStatus: status,
    );
  }

  double topOf(WidgetTester tester, String text) {
    return tester.getTopLeft(find.text(text)).dy;
  }

  testWidgets('shows each track with the reason of its failure', (
    tester,
  ) async {
    await pumpWithStatus(tester, const FailedTransfersScreen(), status);

    expect(find.text('Flora · Jardin'), findsOneWidget);
    expect(find.text('Fichier reçu incomplet ou abîmé'), findsOneWidget);
    expect(find.text('Fichier absent du serveur'), findsOneWidget);
    expect(
      find.text('Fichier trop volumineux pour le serveur'),
      findsOneWidget,
    );
  });

  testWidgets('shows the downloads by title, then the uploads', (tester) async {
    await pumpWithStatus(tester, const FailedTransfersScreen(), status);

    final positions = [
      for (final text in [
        'Téléchargement',
        'Lilas',
        'Violette',
        'Envoi',
        'Rose',
      ])
        topOf(tester, text),
    ];
    expect(positions, orderedEquals([...positions]..sort()));
  });

  testWidgets('shows no title for a way without failure', (tester) async {
    await pumpWithStatus(
      tester,
      const FailedTransfersScreen(),
      status.copyWith(uploads: const TransferProgress()),
    );

    expect(find.text('Téléchargement'), findsOneWidget);
    expect(find.text('Envoi'), findsNothing);
  });

  testWidgets('tells that nothing failed', (tester) async {
    await pumpWithStatus(
      tester,
      const FailedTransfersScreen(),
      const TransferStatus(),
    );

    expect(find.text('Aucune musique en échec'), findsOneWidget);
  });

  testWidgets('fits a small phone with the largest texts', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpWithStatus(
      tester,
      const FailedTransfersScreen(),
      status,
      size: _smallPhoneSize,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('opens from the transfers of the settings', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: TransferTile()),
        ),
        GoRoute(
          path: AppRoutes.failedTransfers,
          builder: (_, _) => const FailedTransfersScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpWithStatus(
      tester,
      MaterialApp.router(routerConfig: router),
      status,
    );

    await tester.tap(find.text('Voir les musiques en échec'));
    await tester.pumpAndSettle();

    expect(find.byType(FailedTransfersScreen), findsOneWidget);
    expect(find.text('Lilas'), findsOneWidget);
  });
}
