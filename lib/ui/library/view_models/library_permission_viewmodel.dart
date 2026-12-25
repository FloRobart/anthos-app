import 'package:anthos_app/data/services/permissions/audio_permission.dart';
import 'package:anthos_app/data/services/sync/library_refresher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the application must ask for the permission to read the music of the device.
final isAudioPermissionMissingProvider = FutureProvider.autoDispose<bool>((
  ref,
) async {
  final audioPermission = ref.read(audioPermissionProvider);
  if (!audioPermission.isRequired) return false;

  return !await audioPermission.isGranted();
});

/// Provides the [LibraryPermissionViewModel].
final libraryPermissionViewModelProvider = Provider<LibraryPermissionViewModel>(
  (ref) {
    return LibraryPermissionViewModel(
      audioPermission: ref.read(audioPermissionProvider),
      libraryRefresher: ref.read(libraryRefresherProvider),
    );
  },
);

/// Asks for the permission to read the music of the device, then reads it.
class LibraryPermissionViewModel {
  const LibraryPermissionViewModel({
    required this.audioPermission,
    required this.libraryRefresher,
  });

  final AudioPermission audioPermission;
  final LibraryRefresher libraryRefresher;

  /// Asks for the permission. When the user refused it for good, opens the settings of the
  /// application instead. Returns whether it is granted.
  Future<bool> requestPermission() async {
    final isGranted = await audioPermission.request();
    if (!isGranted) {
      await audioPermission.openSettings();
      return false;
    }

    await libraryRefresher.refresh();
    return true;
  }
}
