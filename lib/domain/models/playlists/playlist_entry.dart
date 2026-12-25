import 'package:freezed_annotation/freezed_annotation.dart';

part 'playlist_entry.freezed.dart';

/// A track of a playlist. A track removed from a playlist stays as a deleted entry, so that the
/// other devices remove it too.
@freezed
abstract class PlaylistEntry with _$PlaylistEntry {
  const PlaylistEntry._();

  const factory PlaylistEntry({
    required String playlistId,
    required String trackFingerprint,

    /// Place of the track in the playlist: the entries are sorted by it. A track moved between
    /// two others takes a position between theirs, so that no other entry changes.
    required double sortPosition,
    required DateTime modifiedAt,
    @Default(false) bool isDeleted,
    @Default(0) int localRevision,
  }) = _PlaylistEntry;

  /// The key of the entry: one per track of a playlist.
  String get key => buildKey(playlistId, trackFingerprint);

  bool get hasLocalChanges => localRevision > 0;

  static String buildKey(String playlistId, String trackFingerprint) {
    return '$playlistId/$trackFingerprint';
  }
}
