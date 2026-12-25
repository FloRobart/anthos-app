import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/models/scan/scanned_track_file.dart';
import 'package:anthos_app/data/services/scan/library_scanner.dart';

/// The web application has no music files of its own: it plays the ones of the server.
LibraryScanner createLibraryScanner({
  required Future<List<String>> Function() readMusicFolders,
}) {
  return _UnsupportedLibraryScanner();
}

Future<String?> findDefaultMusicFolder() async => null;

class _UnsupportedLibraryScanner implements LibraryScanner {
  @override
  bool get isSupported => false;

  @override
  Future<ScanDifference> findChanges(
    Map<String, LocalFileRecord> knownFiles,
  ) async {
    return const ScanDifference(newFiles: [], removedPaths: []);
  }

  @override
  Future<List<ScannedTrackFile>> readFiles(List<FoundAudioFile> files) async =>
      const [];
}
