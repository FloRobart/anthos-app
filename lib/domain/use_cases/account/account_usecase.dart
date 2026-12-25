import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/data/services/api/sync/storage_api_client.dart';
import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/data/services/auth/library_owner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [AccountUseCase].
final accountUseCaseProvider = Provider<AccountUseCase>((ref) {
  return AccountUseCase(
    authManager: ref.read(authNotifierProvider.notifier),
    libraryOwner: ref.read(libraryOwnerProvider),
    storageApiClient: ref.read(storageApiClientProvider),
    coverRepository: ref.read(coverRepositoryProvider),
  );
});

/// What the user does with its account: log out, or delete its music from the server.
class AccountUseCase {
  const AccountUseCase({
    required this.authManager,
    required this.libraryOwner,
    required this.storageApiClient,
    required this.coverRepository,
  });

  final AuthManager authManager;
  final LibraryOwner libraryOwner;
  final StorageApiClient storageApiClient;
  final CoverRepository coverRepository;

  /// Logs the user out: the music of the server leaves this device, the music of the device stays.
  /// The session ends first, so that a synchronisation still running cannot write the library of
  /// the account again once it is detached.
  Future<void> logout() async {
    await authManager.logout();
    await libraryOwner.detach();
    coverRepository.clear();
  }

  /// Deletes the library of the user on the server (files, playlists, frequencies), then logs it
  /// out. The FlorAccess account stays: the other applications use it.
  Future<void> deleteServerLibrary() async {
    await storageApiClient.deleteStorage();
    await logout();
  }
}
