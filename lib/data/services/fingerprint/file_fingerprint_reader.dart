import 'dart:io';
import 'dart:math';

import 'package:anthos_app/data/services/fingerprint/track_fingerprint.dart';

/// The fingerprint of a music file, with its size as it was read.
class FileFingerprint {
  const FileFingerprint({required this.fingerprint, required this.fileSize});

  final String fingerprint;
  final int fileSize;
}

/// Reads the fingerprint of the music file at [path]: only its first and last bytes are read.
/// Throws a [FileSystemException] when the file cannot be read.
FileFingerprint readFileFingerprint(String path) {
  final file = File(path).openSync();

  try {
    final fileSize = file.lengthSync();
    final sampleSize = min(fileSize, fingerprintSampleSize);

    final firstBytes = file.readSync(sampleSize);
    file.setPositionSync(fileSize - sampleSize);
    final lastBytes = file.readSync(sampleSize);

    return FileFingerprint(
      fingerprint: buildTrackFingerprint(
        fileSize: fileSize,
        firstBytes: firstBytes,
        lastBytes: lastBytes,
      ),
      fileSize: fileSize,
    );
  } finally {
    file.closeSync();
  }
}
