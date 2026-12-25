import 'package:anthos_app/domain/models/library/album.dart';
import 'package:anthos_app/domain/models/library/artist.dart';
import 'package:anthos_app/domain/models/library/library_grouping.dart';
import 'package:anthos_app/domain/models/library/library_snapshot.dart';
import 'package:anthos_app/domain/models/library/track_order_cache.dart';
import 'package:anthos_app/domain/models/library/track_ordering.dart';
import 'package:anthos_app/domain/models/library/track_texts.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_sort.dart';
import 'package:anthos_app/utils/search_text.dart';

/// The library as the screens and the playback use it: the tracks that can be played here, by
/// album and by artist, and the playlists. Each list is computed the first time it is read, then
/// kept: a new PlayableLibrary is built at each change of the library.
class PlayableLibrary {
  PlayableLibrary({required this.snapshot, required this.canStream});

  final LibrarySnapshot snapshot;

  /// Whether the tracks of the server can be played: the user is logged in.
  final bool canStream;

  /* Shared by the successive versions of the library */
  static final TrackOrderCache _orderCache = TrackOrderCache();

  final Map<TrackSort, List<Track>> _sortedTracks = {};
  final Map<String, List<Track>> _playlistTracks = {};

  bool get isLoaded => snapshot.isLoaded;

  /// The tracks that can be played here, in no particular order.
  late final List<Track> tracks = List.unmodifiable([
    for (final track in snapshot.tracksByFingerprint.values)
      if (track.isPlayable(canStream: canStream)) track,
  ]);

  late final Map<String, Track> _playableTracksByFingerprint = {
    for (final track in tracks) track.fingerprint: track,
  };

  /// The tracks the user hid, which can be shown again.
  late final List<Track> hiddenTracks = sortTracks(
    snapshot.tracksByFingerprint.values.where((track) => track.isDeleted),
    TrackSort.title,
  );

  late final List<Album> albums = buildAlbums(tracks);

  late final Map<String, Album> _albumsByKey = {
    for (final album in albums) album.key: album,
  };

  late final List<Artist> artists = buildArtists(tracks);

  late final Map<String, Artist> _artistsByKey = {
    for (final artist in artists) artist.key: artist,
  };

  /// The playlists, the favourites first, then by name.
  late final List<Playlist> playlists = _sortPlaylists();

  late final Set<String> favoriteFingerprints = {
    for (final entry
        in snapshot.entriesByPlaylistId[Playlist.favoritesId]?.values ??
            const <PlaylistEntry>[])
      if (!entry.isDeleted) entry.trackFingerprint,
  };

  Track? playableTrack(String fingerprint) {
    return _playableTracksByFingerprint[fingerprint];
  }

  /// Any track of the library, hidden or not, playable here or not.
  Track? track(String fingerprint) => snapshot.tracksByFingerprint[fingerprint];

  Album? album(String key) => _albumsByKey[key];

  Artist? artist(String key) => _artistsByKey[key];

  Playlist? playlist(String id) {
    final playlist = snapshot.playlistsById[id];
    return playlist == null || playlist.isDeleted ? null : playlist;
  }

  bool isFavorite(String fingerprint) {
    return favoriteFingerprints.contains(fingerprint);
  }

  /// The tracks that can be played here, in the order [sort].
  List<Track> sortedTracks(TrackSort sort) {
    return _sortedTracks.putIfAbsent(
      sort,
      () => List.unmodifiable(_orderCache.sort(tracks, sort)),
    );
  }

  /// The tracks of [sortedTracks] whose title, artist, album or genre contain every word of [query].
  List<Track> searchTracks(String query, TrackSort sort) {
    final words = normalizeSearchText(query)
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return sortedTracks(sort);

    return [
      for (final track in sortedTracks(sort))
        if (_containsEveryWord(TrackTexts.of(track).searchText, words)) track,
    ];
  }

  /// The tracks of a playlist that can be played here, in the order of the playlist.
  List<Track> tracksOfPlaylist(String playlistId) {
    return _playlistTracks.putIfAbsent(
      playlistId,
      () => List.unmodifiable(_findTracksOfPlaylist(playlistId)),
    );
  }

  /// The tracks of a source, in their order: the playback in order follows it. The whole library
  /// is in the order the user chose for its list, [librarySort].
  List<Track> tracksOfSource(
    PlaybackSource source, {
    TrackSort librarySort = TrackSort.title,
  }) {
    return switch (source) {
      LibraryPlaybackSource() => sortedTracks(librarySort),
      PlaylistPlaybackSource(:final playlistId) => tracksOfPlaylist(playlistId),
      AlbumPlaybackSource(:final albumKey) =>
        album(albumKey)?.tracks ?? const [],
      ArtistPlaybackSource(:final artistKey) =>
        artist(artistKey)?.tracks ?? const [],
    };
  }

  List<Track> _findTracksOfPlaylist(String playlistId) {
    final entries =
        snapshot.entriesByPlaylistId[playlistId]?.values
            .where((entry) => !entry.isDeleted)
            .toList() ??
        [];
    entries.sort(
      (first, second) => first.sortPosition.compareTo(second.sortPosition),
    );

    return [
      for (final entry in entries)
        ?_playableTracksByFingerprint[entry.trackFingerprint],
    ];
  }

  List<Playlist> _sortPlaylists() {
    final visiblePlaylists = snapshot.playlistsById.values
        .where((playlist) => !playlist.isDeleted)
        .toList();

    return visiblePlaylists..sort((first, second) {
      if (first.isFavorites != second.isFavorites) {
        return first.isFavorites ? -1 : 1;
      }

      return compareTexts(
        normalizeSearchText(first.name),
        normalizeSearchText(second.name),
      );
    });
  }

  bool _containsEveryWord(String text, List<String> words) {
    return words.every(text.contains);
  }
}
