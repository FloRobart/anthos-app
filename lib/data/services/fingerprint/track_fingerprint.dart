import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Bytes read at the start and at the end of a file: enough to tell two music files apart, fast
/// enough to fingerprint a whole library (see the README of anthos-database).
const int fingerprintSampleSize = 65536;

/// The fingerprint of a music file: SHA-256, in lower case hexadecimal, of its size (8 bytes, big
/// endian), its first [fingerprintSampleSize] bytes and its last [fingerprintSampleSize] bytes.
/// A file smaller than that gives its whole content twice.
String buildTrackFingerprint({
  required int fileSize,
  required List<int> firstBytes,
  required List<int> lastBytes,
}) {
  final sizeBytes = ByteData(8)
    ..setUint32(0, fileSize ~/ 0x100000000)
    ..setUint32(4, fileSize % 0x100000000);

  final builder = BytesBuilder(copy: false)
    ..add(sizeBytes.buffer.asUint8List())
    ..add(firstBytes)
    ..add(lastBytes);

  return sha256.convert(builder.takeBytes()).toString();
}
