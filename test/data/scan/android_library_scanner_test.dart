import 'dart:convert';
import 'dart:io';

import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/services/scan/android_library_scanner.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const MethodChannel _androidChannel = MethodChannel(
  'fr.florobart.anthos/android',
);

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('anthos_scan_'));
  tearDown(() {
    messenger.setMockMethodCallHandler(_androidChannel, null);
    folder.deleteSync(recursive: true);
  });

  /// Writes a file of the device, and returns what the MediaStore tells about it: no duration.
  Map<String, Object> addFile(String name, String content) {
    final file = File('${folder.path}/$name')..writeAsStringSync(content);
    return {
      'path': file.path,
      'size': file.lengthSync(),
      'modifiedAtSeconds': 1,
      'durationMs': 0,
    };
  }

  test('leaves out a backup named like a music file, and removes it when the library has it', () async {
    final backup = addFile('AutoBackup_20261220_180010158.wav', 'PK backup');
    final music = addFile('music.wav', 'RIFF1234WAVEfmt ');
    messenger.setMockMethodCallHandler(_androidChannel, (_) async {
      return utf8.encode(jsonEncode([backup, music]));
    });

    final backupPath = backup['path']! as String;
    final difference = await AndroidLibraryScanner().findChanges({
      backupPath: LocalFileRecord(
        path: backupPath,
        fingerprint: 'backup',
        size: backup['size']! as int,
        modifiedAtMilliseconds: 1000,
        isDownloaded: false,
      ),
    });

    expect(difference.newFiles.map((file) => file.path), [music['path']]);
    expect(difference.removedPaths, [backupPath]);
  });
}
