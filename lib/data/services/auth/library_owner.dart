import 'package:anthos_app/config/shared_preferences_keys.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/sync_changes_repository.dart';
import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provides the [LibraryOwner].
final libraryOwnerProvider = Provider<LibraryOwner>((ref) {
  return LibraryOwner(
    preferences: ref.read(sharedPreferencesProvider),
    syncChangesRepository: ref.read(syncChangesRepositoryProvider),
    deviceFiles: ref.read(deviceFilesProvider),
  );
});

/// Remembers the account the library of this device is synchronised with: the library of an
/// account never goes to another one.
class LibraryOwner {
  const LibraryOwner({
    required this.preferences,
    required this.syncChangesRepository,
    required this.deviceFiles,
  });

  final SharedPreferences preferences;
  final SyncChangesRepository syncChangesRepository;
  final DeviceFiles deviceFiles;

  /// Gives the library to the account of [email]. A library synchronised with another account
  /// is detached from it first.
  Future<void> giveTo(String? email) async {
    final ownerEmail = preferences.getString(
      SharedPreferencesKeys.libraryOwnerEmail,
    );
    if (ownerEmail != null && ownerEmail != email) await detach();

    if (email == null) return;
    await preferences.setString(SharedPreferencesKeys.libraryOwnerEmail, email);
  }

  /// Detaches the library from its account: what came from the server leaves this device.
  Future<void> detach() async {
    final downloadedPaths = syncChangesRepository.detachFromAccount();
    await deviceFiles.deleteFiles(downloadedPaths);
    await preferences.remove(SharedPreferencesKeys.libraryOwnerEmail);
  }
}
