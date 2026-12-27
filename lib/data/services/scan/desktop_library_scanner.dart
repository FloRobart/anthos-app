import 'dart:io';
import 'dart:isolate';

import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/models/scan/scanned_track_file.dart';
import 'package:anthos_app/data/services/fingerprint/file_fingerprint_reader.dart';
import 'package:anthos_app/data/services/scan/audio_content_checker.dart';
import 'package:anthos_app/data/services/scan/audio_formats.dart';
import 'package:anthos_app/data/services/scan/library_scanner.dart';
import 'package:audio_metadata_reader/audio_metadata_reader.dart';

/// Finds the music of a computer in the folders the user chose, and reads the tags of the files.
class DesktopLibraryScanner implements LibraryScanner {
  DesktopLibraryScanner({required this.readMusicFolders});

  /// The folders to scan, read at each scan: the user may change them.
  final Future<List<String>> Function() readMusicFolders;

  @override
  bool get isSupported => true;

  @override
  Future<ScanDifference> findChanges(
    Map<String, LocalFileRecord> knownFiles,
  ) async {
    final folders = await readMusicFolders();

    return Isolate.run(() async {
      return compareFoundFiles(await _listAudioFiles(folders), knownFiles);
    });
  }

  @override
  Future<List<ScannedTrackFile>> readFiles(List<FoundAudioFile> files) {
    return Isolate.run(() {
      return [for (final file in files) ?_readFile(file)];
    });
  }
}

/// The music files of the folders and of their sub-folders. A folder that cannot be read is
/// left out, without stopping the scan.
Future<List<FoundAudioFile>> _listAudioFiles(List<String> folders) async {
  final filesByPath = <String, FoundAudioFile>{};

  for (final folder in folders) {
    final entities = Directory(folder)
        .list(recursive: true, followLinks: false)
        .handleError((Object error) {});

    await for (final entity in entities) {
      if (entity is! File || !isSupportedAudioFile(entity.path)) continue;

      filesByPath[entity.path] = _describeFile(entity);
    }
  }

  return filesByPath.values.toList();
}

FoundAudioFile _describeFile(File file) {
  final status = file.statSync();

  return FoundAudioFile(
    path: file.path,
    size: status.size,
    modifiedAtMilliseconds: status.modified.millisecondsSinceEpoch,
  );
}

/// Reads the fingerprint and the tags of a file. Null when it cannot be read, or is not music.
ScannedTrackFile? _readFile(FoundAudioFile file) {
  try {
    final metadata = _readMetadata(file.path);
    final duration = metadata?.duration ?? Duration.zero;
    if (isFakeAudioFile(file.path, duration: duration)) return null;

    final fileFingerprint = readFileFingerprint(file.path);

    return ScannedTrackFile(
      path: file.path,
      fingerprint: fileFingerprint.fingerprint,
      size: fileFingerprint.fileSize,
      modifiedAtMilliseconds: file.modifiedAtMilliseconds,
      fileExtension: readFileExtension(file.path),
      title: metadata?.title,
      artist: metadata?.artist,
      album: metadata?.album,
      albumArtist: metadata?.albumArtist,
      genre: metadata?.genres.firstOrNull,
      releaseYear: metadata?.year?.year,
      trackNumber: metadata?.trackNumber,
      discNumber: metadata?.discNumber,
      duration: duration,
    );
  } on FileSystemException {
    return null;
  }
}

/// The tags of a file, null when the file has none or when they cannot be read.
AudioMetadata? _readMetadata(String path) {
  try {
    return readMetadata(File(path));
  } catch (error) {
    return null;
  }
}
