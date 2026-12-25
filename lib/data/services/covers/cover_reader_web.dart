import 'dart:typed_data';

import 'package:anthos_app/data/services/covers/cover_reader.dart';

/// The web application has no music files of its own: its covers come from the server.
CoverReader createCoverReader() => _NoCoverReader();

class _NoCoverReader implements CoverReader {
  @override
  Future<Uint8List?> readCover(String path, int maximumSize) async => null;
}
