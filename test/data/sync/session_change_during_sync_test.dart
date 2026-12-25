import 'dart:async';

import 'package:anthos_app/config/shared_preferences_keys.dart';
import 'package:anthos_app/data/models/sync/local_changes.dart';
import 'package:anthos_app/data/models/sync/server_rows.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/library_storage.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/services/api/sync/sync_api_client.dart';
import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:anthos_app/data/services/sync/sync_service.dart';
import 'package:anthos_app/domain/models/sync/sync_status.dart';
import 'package:anthos_app/domain/use_cases/account/account_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_library_storage.dart';
import '../../helpers/test_jwt.dart';

const int _formerAccountCursor = 42;

void main() {
  late _FakeSyncApiClient syncApiClient;
  late ProviderContainer container;
  late LibraryStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesKeys.jwtToken: buildTestJwt('first@example.com'),
    });
    final preferences = await SharedPreferences.getInstance();
    syncApiClient = _FakeSyncApiClient();
    store = LibraryStore(
      storage: FakeLibraryStorage(Future.value(_emptyStoredLibrary)),
    );
    await store.load();

    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        libraryStoreProvider.overrideWithValue(store),
        syncApiClientProvider.overrideWithValue(syncApiClient),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('writes the answer of the server while the session lasts', () async {
    final synchronisation = container.read(syncServiceProvider).synchronize();
    await syncApiClient.waitForFetches(1);
    syncApiClient.answerFetch(0, cursor: _formerAccountCursor);
    await synchronisation;

    expect(store.state.syncCursor, _formerAccountCursor);
  });

  test('ignores an answer of the server that comes after a logout', () async {
    final syncService = container.read(syncServiceProvider);
    final synchronisation = syncService.synchronize();
    await syncApiClient.waitForFetches(1);

    await container.read(accountUseCaseProvider).logout();
    syncApiClient.answerFetch(0, cursor: _formerAccountCursor);
    await synchronisation;

    /* A cursor kept from the former account would hide the library of the next one */
    expect(store.state.syncCursor, 0);
    expect(syncService.status.state, SyncState.idle);
  });

  test(
    'synchronises the account logged in while the former one was synchronising',
    () async {
      final syncService = container.read(syncServiceProvider);
      final synchronisation = syncService.synchronize();
      await syncApiClient.waitForFetches(1);

      await container.read(accountUseCaseProvider).logout();
      await container
          .read(authNotifierProvider.notifier)
          .login(buildTestJwt('second@example.com'));
      await syncService.synchronize();
      syncApiClient.answerFetch(0, cursor: _formerAccountCursor);
      await syncApiClient.waitForFetches(2);
      syncApiClient.answerFetch(1, cursor: 7);
      await synchronisation;

      expect(syncApiClient.fetchedSince, [0, 0]);
      expect(store.state.syncCursor, 7);
    },
  );
}

const StoredLibrary _emptyStoredLibrary = StoredLibrary(
  tracks: [],
  localFiles: [],
  playlists: [],
  playlistEntries: [],
  syncCursor: 0,
);

/// A server that answers to each reading of the changes when the test says so.
class _FakeSyncApiClient implements SyncApiClient {
  final List<int> fetchedSince = [];
  final List<Completer<ServerChangesPage>> _answers = [];

  Future<void> waitForFetches(int count) async {
    while (_answers.length < count) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  void answerFetch(int index, {required int cursor}) {
    _answers[index].complete(
      ServerChangesPage(
        tracks: const [],
        playlists: const [],
        playlistEntries: const [],
        cursor: cursor,
        hasMore: false,
      ),
    );
  }

  @override
  Future<void> sendChanges(LocalChanges changes) async {}

  @override
  Future<ServerChangesPage> fetchChanges(int since) {
    final answer = Completer<ServerChangesPage>();
    fetchedSince.add(since);
    _answers.add(answer);

    return answer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}
