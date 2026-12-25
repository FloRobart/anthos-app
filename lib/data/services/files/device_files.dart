import 'dart:typed_data';

import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/services/files/device_files_factory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [DeviceFiles] of the platform.
final deviceFilesProvider = Provider<DeviceFiles>((ref) => createDeviceFiles());

/// The files of the device the application reads and writes. The web application has none: it
/// plays the music files of the server.
abstract class DeviceFiles {
  /// Whether the platform gives access to files: false on the web.
  bool get isAvailable;

  /// Folder where the music files downloaded from the server are written.
  Future<String> downloadFolderPath();

  /// Path of the file where the music file of a track is downloaded.
  Future<String> downloadPathOf(String fingerprint, String fileExtension);

  Future<void> deleteFiles(Iterable<String> paths);

  /// The paths of [paths] whose file is not there anymore.
  Future<List<String>> findMissingFiles(List<String> paths);

  Stream<List<int>> openRead(String path);

  /// The size of the file at [path], in bytes. Null when it is not there anymore.
  Future<int?> readFileSize(String path);

  /// Checks a downloaded file against the fingerprint of its track, then moves it from
  /// [partialPath] to [finalPath]. Returns the file, or null when it is not the expected music:
  /// it is deleted then.
  Future<LocalFileRecord?> finishDownload({
    required String partialPath,
    required String finalPath,
    required String expectedFingerprint,
  });

  /// Writes the cover of a track in a file, for the notification and Android Auto. Returns its path.
  Future<String> writeCoverFile(String fingerprint, Uint8List bytes);
}
