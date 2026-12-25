import 'dart:typed_data';

/// Reads the covers embedded in the music files of the device.
abstract class CoverReader {
  /// The cover of the file at [path], whose sides are at most about [maximumSize] pixels.
  /// Null when the file has none.
  Future<Uint8List?> readCover(String path, int maximumSize);
}
