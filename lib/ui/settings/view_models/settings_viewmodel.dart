import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/data/services/api/sync/storage_api_client.dart';
import 'package:anthos_app/data/services/scan/library_scan_service.dart';
import 'package:anthos_app/data/services/sync/library_refresher.dart';
import 'package:anthos_app/data/services/sync/sync_service.dart';
import 'package:anthos_app/domain/models/settings/app_settings.dart';
import 'package:anthos_app/domain/models/sync/storage_usage.dart';
import 'package:anthos_app/domain/use_cases/account/account_usecase.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [SettingsViewModel].
final settingsViewModelProvider = Provider<SettingsViewModel>((ref) {
  return SettingsViewModel(
    settingsRepository: ref.read(settingsRepositoryProvider),
    accountUseCase: ref.read(accountUseCaseProvider),
    syncService: ref.read(syncServiceProvider),
    libraryRefresher: ref.read(libraryRefresherProvider),
    storageApiClient: ref.read(storageApiClientProvider),
  );
});

/// The space the user takes on the server, read again each time the settings open.
final storageUsageProvider = FutureProvider.autoDispose<StorageUsage>((ref) {
  return ref.read(settingsViewModelProvider).fetchStorageUsage();
});

/// What the user does in the settings.
class SettingsViewModel {
  const SettingsViewModel({
    required this.settingsRepository,
    required this.accountUseCase,
    required this.syncService,
    required this.libraryRefresher,
    required this.storageApiClient,
  });

  final SettingsRepository settingsRepository;
  final AccountUseCase accountUseCase;
  final SyncService syncService;
  final LibraryRefresher libraryRefresher;
  final StorageApiClient storageApiClient;

  /*==========================================================================*/
  /* Account                                                                  */
  /*==========================================================================*/

  Future<void> synchronizeNow() => syncService.synchronize();

  Future<StorageUsage> fetchStorageUsage() =>
      storageApiClient.fetchStorageUsage();

  Future<void> logout() => accountUseCase.logout();

  /// Deletes the library of the user from the server, then logs out. Returns false when the
  /// server could not delete it: the user stays logged in.
  Future<bool> deleteServerLibrary() async {
    try {
      await accountUseCase.deleteServerLibrary();
      return true;
    } catch (error) {
      debugPrint('Deletion of the server library failed: $error');
      return false;
    }
  }

  Future<void> setUploadEnabled(bool isEnabled) {
    return _update((settings) => settings.copyWith(isUploadEnabled: isEnabled));
  }

  Future<void> setDownloadEnabled(bool isEnabled) {
    return _update(
      (settings) => settings.copyWith(isDownloadEnabled: isEnabled),
    );
  }

  Future<void> setMeteredTransfersAllowed(bool isAllowed) {
    return _update(
      (settings) => settings.copyWith(areMeteredTransfersAllowed: isAllowed),
    );
  }

  /*==========================================================================*/
  /* Library                                                                  */
  /*==========================================================================*/

  Future<void> refreshLibrary() => libraryRefresher.refresh();

  /// Asks the user for a folder of music, adds it to the scanned ones, then scans it.
  Future<void> addMusicFolder() async {
    final folderUri = await FilePicker.pickDirectory(
      dialogTitle: 'Dossier de musique',
    );
    if (folderUri == null) return;

    final folders = await readMusicFolders(settingsRepository);
    final newFolder = folderUri.toFilePath();
    if (folders.contains(newFolder)) return;

    await _update(
      (settings) => settings.copyWith(musicFolders: [...folders, newFolder]),
    );
    await refreshLibrary();
  }

  /// Stops scanning a folder: its music leaves the library of this device.
  Future<void> removeMusicFolder(String folder) async {
    final folders = await readMusicFolders(settingsRepository);

    await _update(
      (settings) => settings.copyWith(
        musicFolders: [
          for (final musicFolder in folders)
            if (musicFolder != folder) musicFolder,
        ],
      ),
    );
    await refreshLibrary();
  }

  /*==========================================================================*/
  /* Playback                                                                 */
  /*==========================================================================*/

  Future<void> setCrossfade(Duration crossfade) {
    return _update((settings) => settings.copyWith(crossfade: crossfade));
  }

  Future<void> setEqualizerEnabled(bool isEnabled) {
    return _update(
      (settings) => settings.copyWith(isEqualizerEnabled: isEnabled),
    );
  }

  Future<void> setEqualizerGains(List<double> gains) {
    return _update(
      (settings) => settings.copyWith(equalizerGains: List.unmodifiable(gains)),
    );
  }

  Future<void> _update(AppSettings Function(AppSettings settings) change) {
    return settingsRepository.update(change);
  }
}
