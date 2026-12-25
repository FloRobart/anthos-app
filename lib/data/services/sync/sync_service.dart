import 'dart:async';

import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/library/sync_changes_repository.dart';
import 'package:anthos_app/data/services/api/sync/sync_api_client.dart';
import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/domain/models/sync/sync_status.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

/* Requests of one synchronisation at most: a library changed during the synchronisation is sent
   by the next one, instead of keeping this one going */
const int _maximumRequestsPerSynchronisation = 200;

/// Thrown when the session changed during a synchronisation: what the server answered belongs to
/// the former account, and must not reach the library.
class _SessionChangedException implements Exception {
  const _SessionChangedException();
}

/// Provides the [SyncService].
final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    syncApiClient: ref.read(syncApiClientProvider),
    syncChangesRepository: ref.read(syncChangesRepositoryProvider),
    store: ref.read(libraryStoreProvider),
    authManager: ref.read(authNotifierProvider.notifier),
  );
  ref.onDispose(service.dispose);

  return service;
});

/// Synchronises the library with the server: sends the changes of this device, then receives the
/// ones of the other devices. Only when the user is logged in.
class SyncService {
  SyncService({
    required this.syncApiClient,
    required this.syncChangesRepository,
    required this.store,
    required this.authManager,
  });

  final SyncApiClient syncApiClient;
  final SyncChangesRepository syncChangesRepository;
  final LibraryStore store;
  final AuthManager authManager;

  final BehaviorSubject<SyncStatus> _status = BehaviorSubject.seeded(
    const SyncStatus(),
  );
  final StreamController<void> _synchronised = StreamController.broadcast();
  Timer? _delayedSynchronisation;
  bool _isRunning = false;
  bool _isRequestedAgain = false;

  SyncStatus get status => _status.value;

  Stream<SyncStatus> get statusChanges => _status.stream;

  /// Emits after each synchronisation that succeeded: the files to transfer may have changed.
  Stream<void> get synchronised => _synchronised.stream;

  /// Synchronises after [delay], so that the changes made meanwhile go together.
  void scheduleSynchronisation({
    Duration delay = Constantes.synchronisationDelay,
  }) {
    if (!authManager.isAuthenticated) return;

    _delayedSynchronisation?.cancel();
    _delayedSynchronisation = Timer(delay, synchronize);
  }

  /// Synchronises now. Asked while a synchronisation runs, another one follows it.
  Future<void> synchronize() async {
    _delayedSynchronisation?.cancel();
    if (!authManager.isAuthenticated) return;

    if (_isRunning) {
      _isRequestedAgain = true;
      return;
    }

    final sessionJwt = authManager.getJwt;
    _isRunning = true;
    _status.add(status.copyWith(state: SyncState.running, failure: null));
    try {
      await _synchronizeUntilUpToDate(sessionJwt);
      _status.add(SyncStatus(lastSuccessAt: DateTime.now()));
      _synchronised.add(null);
    } on _SessionChangedException {
      _status.add(const SyncStatus());
    } catch (error) {
      debugPrint('Synchronisation failed: $error');
      _status.add(
        status.copyWith(
          state: SyncState.failed,
          failure: _describeFailure(error),
        ),
      );
    } finally {
      _isRunning = false;
    }

    /* The user logged in again meanwhile: the new session has its own synchronisation */
    final hasNewSession = authManager.getJwt != sessionJwt;
    if (hasNewSession && _isRequestedAgain) await synchronize();
  }

  /// Stops the synchronisations, after a logout.
  void stop() {
    _delayedSynchronisation?.cancel();
    _status.add(const SyncStatus());
  }

  void dispose() {
    _delayedSynchronisation?.cancel();
    _status.close();
    _synchronised.close();
  }

  Future<void> _synchronizeUntilUpToDate(String? sessionJwt) async {
    await store.ready;

    do {
      _isRequestedAgain = false;
      await _sendLocalChanges(sessionJwt);
      await _receiveServerChanges(sessionJwt);
    } while (_isRequestedAgain && authManager.isAuthenticated);
  }

  Future<void> _sendLocalChanges(String? sessionJwt) async {
    var changes = syncChangesRepository.readLocalChanges();

    for (
      var request = 0;
      request < _maximumRequestsPerSynchronisation;
      request++
    ) {
      if (changes.isEmpty) return;

      await syncApiClient.sendChanges(changes);
      _throwIfSessionChanged(sessionJwt);
      syncChangesRepository.markChangesSent(changes);
      changes = syncChangesRepository.readLocalChanges();
    }
  }

  Future<void> _receiveServerChanges(String? sessionJwt) async {
    for (
      var request = 0;
      request < _maximumRequestsPerSynchronisation;
      request++
    ) {
      final page = await syncApiClient.fetchChanges(
        syncChangesRepository.syncCursor,
      );
      _throwIfSessionChanged(sessionJwt);
      syncChangesRepository.applyServerChanges(page);

      if (!page.hasMore) return;
    }
  }

  /// Checked after each answer of the server, before the library is changed.
  void _throwIfSessionChanged(String? sessionJwt) {
    if (authManager.getJwt == sessionJwt) return;

    throw const _SessionChangedException();
  }

  SyncFailure _describeFailure(Object error) {
    if (error is! DioException) return SyncFailure.refused;

    if (error.response?.statusCode == 401) return SyncFailure.sessionExpired;
    if (error.response == null) return SyncFailure.unreachable;

    return SyncFailure.refused;
  }
}
