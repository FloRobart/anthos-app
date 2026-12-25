import 'dart:typed_data';

import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/services/files/device_files.dart';

DeviceFiles createDeviceFiles() => WebDeviceFiles();

/// The web application has no files: it plays the music files of the server.
class WebDeviceFiles implements DeviceFiles {
  @override
  bool get isAvailable => false;

  @override
  Future<String> downloadFolderPath() =>
      throw UnsupportedError('No files on the web');

  @override
  Future<String> downloadPathOf(String fingerprint, String fileExtension) {
    throw UnsupportedError('No files on the web');
  }

  @override
  Future<void> deleteFiles(Iterable<String> paths) async {}

  @override
  Future<List<String>> findMissingFiles(List<String> paths) async => const [];

  @override
  Stream<List<int>> openRead(String path) => const Stream.empty();

  @override
  Future<int?> readFileSize(String path) async => null;

  @override
  Future<LocalFileRecord?> finishDownload({
    required String partialPath,
    required String finalPath,
    required String expectedFingerprint,
  }) async {
    return null;
  }

  @override
  Future<String> writeCoverFile(String fingerprint, Uint8List bytes) {
    throw UnsupportedError('No files on the web');
  }
}
