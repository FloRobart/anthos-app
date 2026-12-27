import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:anthos_android/anthos_android.dart';
import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/models/scan/scanned_track_file.dart';
import 'package:anthos_app/data/services/fingerprint/file_fingerprint_reader.dart';
import 'package:anthos_app/data/services/scan/audio_content_checker.dart';
import 'package:anthos_app/data/services/scan/audio_formats.dart';
import 'package:anthos_app/data/services/scan/library_scanner.dart';

/// Finds the music of an Android device through its MediaStore, which already knows every music
/// file and its tags: the files themselves are only opened for their fingerprint.
class AndroidLibraryScanner implements LibraryScanner {
  @override
  bool get isSupported => true;

  @override
  Future<ScanDifference> findChanges(
    Map<String, LocalFileRecord> knownFiles,
  ) async {
    final mediaStoreBytes = await AnthosAndroid.readAudioFiles();

    return Isolate.run(() {
      return compareFoundFiles(
        _parseMediaStoreFiles(mediaStoreBytes),
        knownFiles,
      );
    });
  }

  @override
  Future<List<ScannedTrackFile>> readFiles(List<FoundAudioFile> files) {
    return Isolate.run(() {
      return [for (final file in files) ?_readFile(file)];
    });
  }
}

List<FoundAudioFile> _parseMediaStoreFiles(Uint8List bytes) {
  final items = jsonDecode(utf8.decode(bytes));
  if (items is! List) return const [];

  return [
    for (final item in items)
      if (item is Map) ?_parseMediaStoreFile(Map<String, dynamic>.from(item)),
  ];
}

/// A file of the MediaStore, null when the application cannot play it. The MediaStore trusts the
/// extensions: the fake music files are left out here, so that the ones already in the library leave it.
FoundAudioFile? _parseMediaStoreFile(Map<String, dynamic> json) {
  final path = json['path'];
  final size = json['size'];
  if (path is! String || size is! num || size <= 0) return null;
  if (!isSupportedAudioFile(path)) return null;

  final duration = Duration(milliseconds: _readInt(json, 'durationMs'));
  if (isFakeAudioFile(path, duration: duration)) return null;

  return FoundAudioFile(
    path: path,
    size: size.toInt(),
    modifiedAtMilliseconds: _readInt(json, 'modifiedAtSeconds') * 1000,
    tags: FoundAudioTags(
      title: _readText(json, 'title'),
      artist: _readText(json, 'artist'),
      album: _readText(json, 'album'),
      albumArtist: _readText(json, 'albumArtist'),
      genre: _readText(json, 'genre'),
      releaseYear: _readOptionalInt(json, 'year'),
      trackNumber: _readOptionalInt(json, 'trackNumber'),
      discNumber: _readOptionalInt(json, 'discNumber'),
      duration: duration,
    ),
  );
}

/// Reads the fingerprint of a file found in the MediaStore. Null when it cannot be read.
ScannedTrackFile? _readFile(FoundAudioFile file) {
  try {
    final fileFingerprint = readFileFingerprint(file.path);
    final tags = file.tags;

    return ScannedTrackFile(
      path: file.path,
      fingerprint: fileFingerprint.fingerprint,
      size: fileFingerprint.fileSize,
      modifiedAtMilliseconds: file.modifiedAtMilliseconds,
      fileExtension: readFileExtension(file.path),
      title: tags?.title,
      artist: tags?.artist,
      album: tags?.album,
      albumArtist: tags?.albumArtist,
      genre: tags?.genre,
      releaseYear: tags?.releaseYear,
      trackNumber: tags?.trackNumber,
      discNumber: tags?.discNumber,
      duration: tags?.duration ?? Duration.zero,
    );
  } on FileSystemException {
    return null;
  }
}

String? _readText(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

int _readInt(Map<String, dynamic> json, String key) {
  return _readOptionalInt(json, key) ?? 0;
}

int? _readOptionalInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is num ? value.toInt() : null;
}
