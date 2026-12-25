import 'package:anthos_app/domain/models/tracks/track.dart';

/* Bounds of the numbers of the tags the server keeps: a year of the calendar, and a SMALLINT */
const int _latestYear = 9999;
const int _largestTagNumber = 32767;

/// A music file found on this device, with its fingerprint and its tags.
class ScannedTrackFile {
  ScannedTrackFile({
    required this.path,
    required this.fingerprint,
    required this.size,
    required this.modifiedAtMilliseconds,
    required this.fileExtension,
    required String? title,
    required this.artist,
    required this.album,
    required this.albumArtist,
    required this.genre,
    required int? releaseYear,
    required int? trackNumber,
    required int? discNumber,
    required this.duration,
  }) : title = _cleanTitle(title, path),
       releaseYear = _keepInRange(releaseYear, _latestYear),
       trackNumber = _keepInRange(trackNumber, _largestTagNumber),
       discNumber = _keepInRange(discNumber, _largestTagNumber);

  final String path;
  final String fingerprint;
  final int size;
  final int modifiedAtMilliseconds;
  final String fileExtension;

  /// The title of the tags, or the name of the file without its extension.
  final String title;
  final String? artist;
  final String? album;
  final String? albumArtist;
  final String? genre;
  final int? releaseYear;
  final int? trackNumber;
  final int? discNumber;
  final Duration duration;

  /// A new track of the library, made from this file.
  Track toNewTrack(DateTime addedAt) {
    return Track(
      fingerprint: fingerprint,
      title: title,
      artist: artist,
      album: album,
      albumArtist: albumArtist,
      genre: genre,
      releaseYear: releaseYear,
      trackNumber: trackNumber,
      discNumber: discNumber,
      duration: duration,
      fileSize: size,
      fileExtension: fileExtension,
      localPath: path,
      addedAt: addedAt,
      /* Sent to the server at the next synchronisation */
      localRevision: 1,
    );
  }

  /// [track] with the tags of this file: the file of the device is the reference for its own tags.
  Track updateTrack(Track track) {
    return track.copyWith(
      title: title,
      artist: artist,
      album: album,
      albumArtist: albumArtist,
      genre: genre,
      releaseYear: releaseYear,
      trackNumber: trackNumber,
      discNumber: discNumber,
      duration: duration,
      fileSize: size,
      fileExtension: fileExtension,
      localPath: track.localPath ?? path,
    );
  }

  static String _cleanTitle(String? title, String path) {
    final trimmedTitle = title?.trim() ?? '';
    if (trimmedTitle.isNotEmpty) return trimmedTitle;

    final fileName = path.split(RegExp(r'[/\\]')).last;
    final dotIndex = fileName.lastIndexOf('.');
    final nameWithoutExtension = dotIndex > 0
        ? fileName.substring(0, dotIndex)
        : fileName;

    return nameWithoutExtension.trim().isEmpty
        ? fileName
        : nameWithoutExtension;
  }

  /// The number, or null when the server would refuse it.
  static int? _keepInRange(int? number, int largest) {
    if (number == null || number < 1 || number > largest) return null;

    return number;
  }
}
