import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/services/scan/library_scanner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  LocalFileRecord knownFile(String path, {int size = 100, int modifiedAt = 1}) {
    return LocalFileRecord(
      path: path,
      fingerprint: 'fingerprint of $path',
      size: size,
      modifiedAtMilliseconds: modifiedAt,
      isDownloaded: false,
    );
  }

  FoundAudioFile foundFile(String path, {int size = 100, int modifiedAt = 1}) {
    return FoundAudioFile(
      path: path,
      size: size,
      modifiedAtMilliseconds: modifiedAt,
    );
  }

  test(
    'reads only the new and changed files, and removes the missing ones',
    () {
      final difference = compareFoundFiles(
        [
          foundFile('/music/same.mp3'),
          foundFile('/music/resized.mp3', size: 200),
          foundFile('/music/touched.mp3', modifiedAt: 2),
          foundFile('/music/new.mp3'),
        ],
        {
          '/music/same.mp3': knownFile('/music/same.mp3'),
          '/music/resized.mp3': knownFile('/music/resized.mp3'),
          '/music/touched.mp3': knownFile('/music/touched.mp3'),
          '/music/removed.mp3': knownFile('/music/removed.mp3'),
        },
      );

      expect(difference.newFiles.map((file) => file.path), [
        '/music/resized.mp3',
        '/music/touched.mp3',
        '/music/new.mp3',
      ]);
      expect(difference.removedPaths, ['/music/removed.mp3']);
    },
  );
}
