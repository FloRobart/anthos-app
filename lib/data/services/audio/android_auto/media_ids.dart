import 'dart:convert';

import 'package:anthos_app/domain/models/playback/playback_source.dart';

/// The folders of the root of Android Auto.
enum MediaFolder { playlists, albums, artists }

/// What a media id of Android Auto stands for.
sealed class MediaId {
  const MediaId();
}

/// Plays a source at random.
class ShuffleMediaId extends MediaId {
  const ShuffleMediaId(this.source);

  final PlaybackSource source;
}

/// Lists the playlists, the albums or the artists.
class FolderMediaId extends MediaId {
  const FolderMediaId(this.folder);

  final MediaFolder folder;
}

/// Lists the tracks of a source.
class SourceMediaId extends MediaId {
  const SourceMediaId(this.source);

  final PlaybackSource source;
}

/// Plays a track, then the rest of its source.
class TrackMediaId extends MediaId {
  const TrackMediaId(this.source, this.fingerprint);

  final PlaybackSource source;
  final String fingerprint;
}

/// Writes and reads the media ids of Android Auto. A source is written in base64: the keys of
/// the albums hold any character.
abstract final class MediaIds {
  static const String _separator = '|';
  static const String _shuffleKind = 'shuffle';
  static const String _folderKind = 'folder';
  static const String _sourceKind = 'source';
  static const String _trackKind = 'track';

  static String shuffle(PlaybackSource source) {
    return [_shuffleKind, _encodeSource(source)].join(_separator);
  }

  static String folder(MediaFolder folder) {
    return [_folderKind, folder.name].join(_separator);
  }

  static String source(PlaybackSource source) {
    return [_sourceKind, _encodeSource(source)].join(_separator);
  }

  static String track(PlaybackSource source, String fingerprint) {
    return [_trackKind, _encodeSource(source), fingerprint].join(_separator);
  }

  /// Reads a media id written by this class. Null for any other one.
  static MediaId? parse(String mediaId) {
    final parts = mediaId.split(_separator);

    try {
      return switch (parts) {
        [_shuffleKind, final source] => ShuffleMediaId(_decodeSource(source)),
        [_folderKind, final folder] => FolderMediaId(
          MediaFolder.values.byName(folder),
        ),
        [_sourceKind, final source] => SourceMediaId(_decodeSource(source)),
        [_trackKind, final source, final fingerprint] => TrackMediaId(
          _decodeSource(source),
          fingerprint,
        ),
        _ => null,
      };
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  static String _encodeSource(PlaybackSource source) {
    return base64Url.encode(utf8.encode(source.encode()));
  }

  static PlaybackSource _decodeSource(String text) {
    return PlaybackSource.decode(utf8.decode(base64Url.decode(text)));
  }
}
