import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/services/audio/android_auto/media_ids.dart';
import 'package:anthos_app/data/services/audio/android_auto/media_items.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/domain/models/tracks/track_sort.dart';
import 'package:audio_service/audio_service.dart';

/// The tree Android Auto browses: the random playback of the whole library first, then the
/// favourites, the playlists, the albums and the artists.
class AndroidAutoBrowser {
  const AndroidAutoBrowser();

  /// The items of the folder [parentMediaId], at most [Constantes.maximumAndroidAutoItems].
  List<MediaItem> getChildren(
    String parentMediaId,
    PlayableLibrary library, {
    required TrackSort librarySort,
  }) {
    if (parentMediaId == AudioService.browsableRootId) return _buildRoot();

    final items = switch (MediaIds.parse(parentMediaId)) {
      FolderMediaId(:final folder) => _buildFolder(folder, library),
      SourceMediaId(:final source) => _buildSource(
        source,
        library,
        librarySort,
      ),
      _ => const <MediaItem>[],
    };

    return items.take(Constantes.maximumAndroidAutoItems).toList();
  }

  List<MediaItem> _buildRoot() {
    return [
      buildShuffleMediaItem(
        const PlaybackSource.library(),
        'Tout en aléatoire',
      ),
      buildFolderMediaItem(
        id: MediaIds.source(
          const PlaybackSource.playlist(Playlist.favoritesId),
        ),
        title: Playlist.favoritesName,
      ),
      buildFolderMediaItem(
        id: MediaIds.folder(MediaFolder.playlists),
        title: 'Playlists',
      ),
      buildFolderMediaItem(
        id: MediaIds.folder(MediaFolder.albums),
        title: 'Albums',
      ),
      buildFolderMediaItem(
        id: MediaIds.folder(MediaFolder.artists),
        title: 'Artistes',
      ),
    ];
  }

  Iterable<MediaItem> _buildFolder(
    MediaFolder folder,
    PlayableLibrary library,
  ) {
    return switch (folder) {
      MediaFolder.playlists => library.playlists.map(
        (playlist) => buildFolderMediaItem(
          id: MediaIds.source(PlaybackSource.playlist(playlist.id)),
          title: playlist.name,
        ),
      ),
      MediaFolder.albums => library.albums.map(
        (album) => buildFolderMediaItem(
          id: MediaIds.source(PlaybackSource.album(album.key)),
          title: album.title,
          subtitle: album.artist ?? unknownArtistName,
        ),
      ),
      MediaFolder.artists => library.artists.map(
        (artist) => buildFolderMediaItem(
          id: MediaIds.source(PlaybackSource.artist(artist.key)),
          title: artist.name ?? unknownArtistName,
        ),
      ),
    };
  }

  /// The tracks of a source, after an item that plays them at random.
  Iterable<MediaItem> _buildSource(
    PlaybackSource source,
    PlayableLibrary library,
    TrackSort librarySort,
  ) sync* {
    final tracks = library.tracksOfSource(source, librarySort: librarySort);
    if (tracks.isEmpty) return;

    yield buildShuffleMediaItem(source, 'Lecture aléatoire');
    for (final track in tracks) {
      yield buildTrackMediaItem(track, source: source);
    }
  }
}
