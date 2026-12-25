import 'package:freezed_annotation/freezed_annotation.dart';

part 'playlist.freezed.dart';

/// A playlist of the user. The favourites are one too, created with the library and never deleted.
@freezed
abstract class Playlist with _$Playlist {
  const Playlist._();

  /// Id of the favourites of every user: the same playlist on every device (see anthos-api).
  static const String favoritesId = '00000000-0000-4000-8000-000000000001';
  static const String favoritesName = 'Favoris';

  const factory Playlist({
    required String id,
    required String name,
    @Default(false) bool isFavorites,

    /// When the playlist was last renamed or deleted, on any device: the latest change wins.
    required DateTime modifiedAt,
    @Default(false) bool isDeleted,

    /// Number of changes the server has not received yet: 0 when it knows the playlist as it is.
    @Default(0) int localRevision,
  }) = _Playlist;

  /// The favourites, before any device changed them: the server creates them at the same date.
  factory Playlist.favorites() {
    return Playlist(
      id: favoritesId,
      name: favoritesName,
      isFavorites: true,
      modifiedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  bool get hasLocalChanges => localRevision > 0;
}
