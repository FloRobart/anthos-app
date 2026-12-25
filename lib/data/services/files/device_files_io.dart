import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/fingerprint/file_fingerprint_reader.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

DeviceFiles createDeviceFiles() => IoDeviceFiles();

/// The files of Android and of the computers.
class IoDeviceFiles implements DeviceFiles {
  @override
  bool get isAvailable => true;

  @override
  Future<String> downloadFolderPath() async {
    final supportFolder = await getApplicationSupportDirectory();
    final downloadFolder = Directory(path.join(supportFolder.path, 'music'));
    await downloadFolder.create(recursive: true);

    return downloadFolder.path;
  }

  @override
  Future<String> downloadPathOf(
    String fingerprint,
    String fileExtension,
  ) async {
    return path.join(await downloadFolderPath(), '$fingerprint.$fileExtension');
  }

  @override
  Future<void> deleteFiles(Iterable<String> paths) async {
    for (final filePath in paths) {
      await _deleteQuietly(File(filePath));
    }
  }

  @override
  Future<List<String>> findMissingFiles(List<String> paths) {
    return Isolate.run(() {
      return [
        for (final filePath in paths)
          if (!File(filePath).existsSync()) filePath,
      ];
    });
  }

  @override
  Stream<List<int>> openRead(String path) => File(path).openRead();

  @override
  Future<int?> readFileSize(String path) async {
    final file = File(path);
    return await file.exists() ? file.length() : null;
  }

  @override
  Future<LocalFileRecord?> finishDownload({
    required String partialPath,
    required String finalPath,
    required String expectedFingerprint,
  }) async {
    final fileFingerprint = await Isolate.run(
      () => readFileFingerprint(partialPath),
    );
    if (fileFingerprint.fingerprint != expectedFingerprint) {
      await _deleteQuietly(File(partialPath));
      return null;
    }

    final finalFile = await File(partialPath).rename(finalPath);
    final status = await finalFile.stat();

    return LocalFileRecord(
      path: finalFile.path,
      fingerprint: expectedFingerprint,
      size: fileFingerprint.fileSize,
      modifiedAtMilliseconds: status.modified.millisecondsSinceEpoch,
      isDownloaded: true,
    );
  }

  @override
  Future<String> writeCoverFile(String fingerprint, Uint8List bytes) async {
    final temporaryFolder = await getTemporaryDirectory();
    final coverFile = File(
      path.join(temporaryFolder.path, 'covers', '$fingerprint.jpg'),
    );

    if (!await coverFile.exists()) {
      await coverFile.parent.create(recursive: true);
      await coverFile.writeAsBytes(bytes, flush: true);
    }

    return coverFile.path;
  }

  /// Deletes a file. One already deleted is ignored.
  Future<void> _deleteQuietly(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      return;
    }
  }
}
