import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:anthos_android/anthos_android.dart';
import 'package:anthos_app/data/services/covers/cover_reader.dart';
import 'package:audio_metadata_reader/audio_metadata_reader.dart';

CoverReader createCoverReader() {
  return Platform.isAndroid ? _AndroidCoverReader() : _DesktopCoverReader();
}

/// Android reads and reduces the covers itself, out of the threads of Flutter.
class _AndroidCoverReader implements CoverReader {
  @override
  Future<Uint8List?> readCover(String path, int maximumSize) {
    return AnthosAndroid.readCover(path, maximumSize);
  }
}

/// The computers read the cover in the tags of the file, out of the main isolate. The image is
/// reduced when it is decoded, at the size it is shown.
class _DesktopCoverReader implements CoverReader {
  @override
  Future<Uint8List?> readCover(String path, int maximumSize) {
    return Isolate.run(() => _readEmbeddedCover(path));
  }
}

Uint8List? _readEmbeddedCover(String path) {
  try {
    final pictures = readMetadata(File(path), getImage: true).pictures;
    return pictures.isEmpty ? null : pictures.first.bytes;
  } catch (error) {
    return null;
  }
}
