import 'package:freezed_annotation/freezed_annotation.dart';

part 'playback_source.freezed.dart';

/// What the playback plays: the whole library, a playlist, an album or an artist. The random
/// playback draws the next track among the tracks of the source.
@freezed
sealed class PlaybackSource with _$PlaybackSource {
  const PlaybackSource._();

  const factory PlaybackSource.library() = LibraryPlaybackSource;
  const factory PlaybackSource.playlist(String playlistId) =
      PlaylistPlaybackSource;
  const factory PlaybackSource.album(String albumKey) = AlbumPlaybackSource;
  const factory PlaybackSource.artist(String artistKey) = ArtistPlaybackSource;

  static const String _libraryKind = 'library';
  static const String _playlistKind = 'playlist';
  static const String _albumKind = 'album';
  static const String _artistKind = 'artist';

  /// Writes the source as a text, to keep it between two launches of the application.
  String encode() {
    return switch (this) {
      LibraryPlaybackSource() => _libraryKind,
      PlaylistPlaybackSource(:final playlistId) => '$_playlistKind:$playlistId',
      AlbumPlaybackSource(:final albumKey) => '$_albumKind:$albumKey',
      ArtistPlaybackSource(:final artistKey) => '$_artistKind:$artistKey',
    };
  }

  /// Reads a source written by [encode]. Anything else is the whole library.
  static PlaybackSource decode(String? text) {
    if (text == null) return const PlaybackSource.library();

    final separatorIndex = text.indexOf(':');
    if (separatorIndex < 0) return const PlaybackSource.library();

    final kind = text.substring(0, separatorIndex);
    final value = text.substring(separatorIndex + 1);

    return switch (kind) {
      _playlistKind => PlaybackSource.playlist(value),
      _albumKind => PlaybackSource.album(value),
      _artistKind => PlaybackSource.artist(value),
      _ => const PlaybackSource.library(),
    };
  }
}
