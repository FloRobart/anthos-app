import 'dart:io';
import 'dart:typed_data';

import 'package:anthos_app/data/services/fingerprint/file_fingerprint_reader.dart';
import 'package:flutter_test/flutter_test.dart';

/* The fingerprints anthos-api computes for the same contents: both sides must agree */
const Map<int, String> _expectedFingerprints = {
  1000: '75967e3a05d584d9f5b5e4e5b7bd55f6b1da8b2300db31a13d9d67ddaa00a387',
  65536: '66f10c0273c620c85b7ebfcdb03a6b3669e9d8d40ee1863400ab36cb06091fa1',
  131072: 'f4fd38d5e923abf89cb0f5cce5d4ebc9cd6475cfebd09d7cc88e2f73b5ea12ca',
  131073: '5b8966a1906ee4f0d0d778c937609c43c39a910b0c34a036abbd0ed68a3d83ae',
  200000: '84e01709c427c78312b2469f33ae47bc3173a5fe9846d068a46e784c66bc9cd0',
};

void main() {
  late Directory folder;

  setUp(
    () => folder = Directory.systemTemp.createTempSync('anthos_fingerprint_'),
  );
  tearDown(() => folder.deleteSync(recursive: true));

  /// A file of [size] bytes, whose byte i is i % 251.
  String writeTestFile(int size) {
    final bytes = Uint8List(size);
    for (var index = 0; index < size; index++) {
      bytes[index] = index % 251;
    }

    final file = File('${folder.path}/file_$size.bin')..writeAsBytesSync(bytes);
    return file.path;
  }

  for (final MapEntry(key: size, value: expectedFingerprint)
      in _expectedFingerprints.entries) {
    test(
      'reads the same fingerprint as the server for a file of $size bytes',
      () {
        final fingerprint = readFileFingerprint(writeTestFile(size));

        expect(fingerprint.fingerprint, expectedFingerprint);
        expect(fingerprint.fileSize, size);
      },
    );
  }

  /* The fingerprint is the identity of a track everywhere: a copy of a file must never be a new track */
  test('reads the same fingerprint for a copy of a file, whatever its name and date', () {
    final originalPath = writeTestFile(200000);
    final copy = File(originalPath).copySync('${folder.path}/copy (1).mp3')
      ..setLastModifiedSync(DateTime.utc(2020, 1, 1));

    expect(
      readFileFingerprint(copy.path).fingerprint,
      readFileFingerprint(originalPath).fingerprint,
    );
  });
}
