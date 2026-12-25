import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'track.freezed.dart';

/// A music of the library, identified by the fingerprint of its file: the same file has the same
/// fingerprint on every device, wherever it is stored.
@freezed
abstract class Track with _$Track {
  const Track._();

  const factory Track({
    required String fingerprint,

    /* Tags of the file */
    required String title,
    String? artist,
    String? album,
    String? albumArtist,
    String? genre,
    int? releaseYear,
    int? trackNumber,
    int? discNumber,
    required Duration duration,

    /* File */
    required int fileSize,

    /// Extension of the file, in lower case and without its dot: "mp3", "flac"...
    required String fileExtension,

    /// Where the file is on this device, null when only the server has it.
    String? localPath,

    /* Random playback */
    @Default(WeightLevel.neutral) int weightLevel,

    /// When the user last changed the frequency, on any device: the latest change wins.
    DateTime? weightChangedAt,

    /* Plays: the ones the server counted, and the ones of this device it has not received yet */
    @Default(0) int syncedPlayCount,
    @Default(0) int pendingPlayCount,
    DateTime? lastPlayedAt,

    /// Hidden by the user on one of its devices: out of the library and of the random playback.
    @Default(false) bool isDeleted,
    DateTime? deletionChangedAt,

    /* Server */
    @Default(false) bool isUploaded,
    @Default(false) bool hasServerCover,
    @Default(false) bool isKnownByServer,

    /// Number of changes the server has not received yet: 0 when it knows the track as it is.
    @Default(0) int localRevision,

    required DateTime addedAt,
  }) = _Track;

  int get playCount => syncedPlayCount + pendingPlayCount;

  bool get isStoredOnDevice => localPath != null;

  bool get hasLocalChanges => localRevision > 0;

  /// The artist the album is sorted under: the artist of the album, or of the track.
  String? get albumArtistOrArtist => albumArtist ?? artist;

  /// Whether the track can be played here: from this device, or from the server when the user is
  /// logged in.
  bool isPlayable({required bool canStream}) {
    if (isDeleted) return false;

    return isStoredOnDevice || (isUploaded && canStream);
  }
}
