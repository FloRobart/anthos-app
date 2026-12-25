import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// Provides the [AudioPermission].
final audioPermissionProvider = Provider<AudioPermission>((ref) {
  return const AudioPermission();
});

/// The permission to read the music files of the device, which only Android asks for: "audio"
/// since Android 13, "storage" before.
class AudioPermission {
  const AudioPermission();

  bool get isRequired {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  Future<bool> isGranted() async {
    if (!isRequired) return true;

    return await Permission.audio.isGranted ||
        await Permission.storage.isGranted;
  }

  /// Asks the user for the permission. Returns whether it is granted.
  Future<bool> request() async {
    if (!isRequired) return true;

    /* One of the two exists on each version of Android: the other answers "denied" at once */
    if (await Permission.audio.request().isGranted) return true;

    return Permission.storage.request().isGranted;
  }

  /// Opens the settings of the application, where the user can grant a permission it refused twice.
  Future<void> openSettings() => openAppSettings();
}
