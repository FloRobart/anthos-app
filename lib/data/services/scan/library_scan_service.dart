import 'dart:async';
import 'dart:math';

import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/library/local_files_repository.dart';
import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/permissions/audio_permission.dart';
import 'package:anthos_app/data/services/scan/library_scanner.dart';
import 'package:anthos_app/data/services/scan/library_scanner_factory.dart';
import 'package:anthos_app/data/services/scan/scan_progress.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

/* Files read together: the library shows them as soon as they are read */
const int _filesPerBatch = 150;

/// Provides the [LibraryScanService].
final libraryScanServiceProvider = Provider<LibraryScanService>((ref) {
  final settingsRepository = ref.read(settingsRepositoryProvider);

  return LibraryScanService(
    scanner: createLibraryScanner(
      readMusicFolders: () => readMusicFolders(settingsRepository),
    ),
    store: ref.read(libraryStoreProvider),
    localFilesRepository: ref.read(localFilesRepositoryProvider),
    audioPermission: ref.read(audioPermissionProvider),
    deviceFiles: ref.read(deviceFilesProvider),
  );
});

/// The music folders to scan on a computer: the ones the user chose, or the music folder of the system.
Future<List<String>> readMusicFolders(
  SettingsRepository settingsRepository,
) async {
  final chosenFolders = settingsRepository.settings.musicFolders;
  if (chosenFolders != null) return chosenFolders;

  final defaultFolder = await findDefaultMusicFolder();
  return [?defaultFolder];
}

/// Scans the music of the device and adds it to the library, a batch of files at a time.
class LibraryScanService {
  LibraryScanService({
    required this.scanner,
    required this.store,
    required this.localFilesRepository,
    required this.audioPermission,
    required this.deviceFiles,
  });

  final LibraryScanner scanner;
  final LibraryStore store;
  final LocalFilesRepository localFilesRepository;
  final AudioPermission audioPermission;
  final DeviceFiles deviceFiles;

  final BehaviorSubject<ScanProgress?> _progress = BehaviorSubject.seeded(null);
  Future<void>? _runningScan;

  bool get isSupported => scanner.isSupported;

  /// Where the current scan stands, null when none is running.
  Stream<ScanProgress?> get progress => _progress.stream;

  /// Scans the device. A scan asked while one runs waits for it, instead of starting another one.
  Future<void> scan() {
    return _runningScan ??= _scan().whenComplete(() => _runningScan = null);
  }

  Future<void> _scan() async {
    if (!scanner.isSupported) return;

    await store.ready;
    if (!await audioPermission.isGranted()) return;

    _progress.add(const ScanProgress.idle());
    try {
      final difference = await scanner.findChanges(
        localFilesRepository.readScannedFiles(),
      );
      localFilesRepository.removeFiles(difference.removedPaths);
      await _readNewFiles(difference.newFiles);
      await _removeMissingDownloads();
    } catch (error, stackTrace) {
      debugPrint('Failed to scan the music of the device: $error\n$stackTrace');
    } finally {
      _progress.add(null);
    }
  }

  Future<void> _readNewFiles(List<FoundAudioFile> files) async {
    for (var start = 0; start < files.length; start += _filesPerBatch) {
      final batch = files.sublist(
        start,
        min(start + _filesPerBatch, files.length),
      );

      localFilesRepository.addScannedFiles(await scanner.readFiles(batch));
      _progress.add(
        ScanProgress(
          readFileCount: start + batch.length,
          newFileCount: files.length,
        ),
      );
    }
  }

  /// Forgets the downloaded files the user or the system deleted.
  Future<void> _removeMissingDownloads() async {
    final downloadedPaths = [
      for (final file in localFilesRepository.readDownloadedFiles()) file.path,
    ];
    if (downloadedPaths.isEmpty) return;

    localFilesRepository.removeFiles(
      await deviceFiles.findMissingFiles(downloadedPaths),
    );
  }
}
