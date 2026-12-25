import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/models/scan/scanned_track_file.dart';

/// The files of a scan compared with the ones the library knows.
class ScanDifference {
  const ScanDifference({required this.newFiles, required this.removedPaths});

  /// The files that are new, or whose size or date changed: they must be read.
  final List<FoundAudioFile> newFiles;

  /// The paths of the files the library knows that are not there anymore.
  final List<String> removedPaths;
}

/// A music file found on the device, before it is read. The tags of the MediaStore come with it
/// on Android; the computers read them from the file.
class FoundAudioFile {
  const FoundAudioFile({
    required this.path,
    required this.size,
    required this.modifiedAtMilliseconds,
    this.tags,
  });

  final String path;
  final int size;
  final int modifiedAtMilliseconds;
  final FoundAudioTags? tags;
}

/// Tags of a music file, as the MediaStore of Android gives them.
class FoundAudioTags {
  const FoundAudioTags({
    required this.title,
    required this.artist,
    required this.album,
    required this.albumArtist,
    required this.genre,
    required this.releaseYear,
    required this.trackNumber,
    required this.discNumber,
    required this.duration,
  });

  final String? title;
  final String? artist;
  final String? album;
  final String? albumArtist;
  final String? genre;
  final int? releaseYear;
  final int? trackNumber;
  final int? discNumber;
  final Duration duration;
}

/// Finds the music files of the device.
abstract class LibraryScanner {
  /// Whether the platform has music files to scan: false on the web.
  bool get isSupported;

  /// Lists the music files of the device, and compares them with [knownFiles] (by path).
  Future<ScanDifference> findChanges(Map<String, LocalFileRecord> knownFiles);

  /// Reads the fingerprint and the tags of new files. A file that cannot be read is left out.
  Future<List<ScannedTrackFile>> readFiles(List<FoundAudioFile> files);
}

/// Compares the files found with the files the library knows: the new or changed ones must be
/// read, the missing ones removed.
ScanDifference compareFoundFiles(
  List<FoundAudioFile> foundFiles,
  Map<String, LocalFileRecord> knownFiles,
) {
  final foundPaths = <String>{};
  final newFiles = <FoundAudioFile>[];

  for (final file in foundFiles) {
    foundPaths.add(file.path);

    final knownFile = knownFiles[file.path];
    final isUnchanged =
        knownFile != null &&
        knownFile.size == file.size &&
        knownFile.modifiedAtMilliseconds == file.modifiedAtMilliseconds;
    if (!isUnchanged) newFiles.add(file);
  }

  return ScanDifference(
    newFiles: newFiles,
    removedPaths: [
      for (final path in knownFiles.keys)
        if (!foundPaths.contains(path)) path,
    ],
  );
}
