import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';

/// The name of what the playback plays: "Toute la bibliothèque", the name of a playlist...
String describePlaybackSource(PlaybackSource source, PlayableLibrary library) {
  return switch (source) {
    LibraryPlaybackSource() => 'Toute la bibliothèque',
    PlaylistPlaybackSource(:final playlistId) =>
      library.playlist(playlistId)?.name ?? 'Playlist',
    AlbumPlaybackSource(:final albumKey) =>
      library.album(albumKey)?.title ?? 'Album',
    ArtistPlaybackSource(:final artistKey) =>
      library.artist(artistKey)?.name ?? unknownArtistName,
  };
}
