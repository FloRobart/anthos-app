import 'dart:async';

import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/data/services/scan/library_scan_service.dart';
import 'package:anthos_app/data/services/sync/sync_service.dart';
import 'package:anthos_app/data/services/sync/transfer_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/* Time between two synchronisations while the application runs: the changes of the other devices
   arrive without any action */
const Duration _periodicSynchronisationInterval = Duration(minutes: 10);

/// Provides the [LibraryRefresher].
final libraryRefresherProvider = Provider<LibraryRefresher>((ref) {
  final refresher = LibraryRefresher(
    store: ref.read(libraryStoreProvider),
    scanService: ref.read(libraryScanServiceProvider),
    syncService: ref.read(syncServiceProvider),
    transferService: ref.read(transferServiceProvider),
    settingsRepository: ref.read(settingsRepositoryProvider),
  );

  ref.listen(authNotifierProvider, (_, status) {
    refresher.onSessionChanged(
      isAuthenticated: status == AuthStatus.authenticated,
    );
  });
  ref.onDispose(refresher.dispose);

  return refresher;
});

/// Keeps the library up to date: scans the device and synchronises with the server at the launch,
/// after each change, at the return in the application, and from time to time.
class LibraryRefresher {
  LibraryRefresher({
    required this.store,
    required this.scanService,
    required this.syncService,
    required this.transferService,
    required this.settingsRepository,
  });

  final LibraryStore store;
  final LibraryScanService scanService;
  final SyncService syncService;
  final TransferService transferService;
  final SettingsRepository settingsRepository;

  final List<StreamSubscription<void>> _subscriptions = [];
  Timer? _periodicSynchronisation;
  DateTime? _leftAt;

  /// Starts the work of the launch, once the library is read: the screens show it meanwhile.
  Future<void> start() async {
    await store.ready;

    _subscriptions
      ..add(
        store.localChanges.listen((_) => syncService.scheduleSynchronisation()),
      )
      ..add(syncService.synchronised.listen((_) => transferService.wakeUp()))
      ..add(
        settingsRepository.changes
            .skip(1)
            .listen((_) => transferService.wakeUp()),
      );
    _periodicSynchronisation = Timer.periodic(
      _periodicSynchronisationInterval,
      (_) => syncService.synchronize(),
    );

    await refresh();
  }

  /// Scans the device, then synchronises: the new music of the device goes with it.
  Future<void> refresh() async {
    await scanService.scan();
    await syncService.synchronize();
  }

  void onSessionChanged({required bool isAuthenticated}) {
    if (isAuthenticated) {
      unawaited(syncService.synchronize());
      return;
    }

    syncService.stop();
    transferService.stop();
  }

  /// The user leaves the application.
  void onLeft() => _leftAt = DateTime.now();

  /// The user comes back: after a long time away, the device may hold new music.
  void onResumed() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (leftAt == null) return;

    final isLongAbsence =
        DateTime.now().difference(leftAt) > Constantes.refreshDelay;
    unawaited(isLongAbsence ? refresh() : transferService.wakeUp());
  }

  void dispose() {
    _periodicSynchronisation?.cancel();
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
  }
}
