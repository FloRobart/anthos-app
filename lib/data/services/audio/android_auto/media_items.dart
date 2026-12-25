import 'package:anthos_app/data/services/audio/android_auto/media_ids.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:audio_service/audio_service.dart';

/// Key of the fingerprint of the track in the extras of its media item.
const String fingerprintExtraKey = 'fingerprint';

/// The media item of a track, for the notification, the lock screen and Android Auto.
MediaItem buildTrackMediaItem(
  Track track, {
  required PlaybackSource source,
  Uri? artUri,
}) {
  return MediaItem(
    id: MediaIds.track(source, track.fingerprint),
    title: track.title,
    artist: track.displayArtist,
    album: track.album,
    genre: track.genre,
    duration: track.duration > Duration.zero ? track.duration : null,
    artUri: artUri,
    extras: {fingerprintExtraKey: track.fingerprint},
  );
}

/// A folder of Android Auto, opened to list what it holds.
MediaItem buildFolderMediaItem({
  required String id,
  required String title,
  String? subtitle,
}) {
  return MediaItem(id: id, title: title, artist: subtitle, playable: false);
}

/// An item of Android Auto that plays a source at random.
MediaItem buildShuffleMediaItem(PlaybackSource source, String title) {
  return MediaItem(id: MediaIds.shuffle(source), title: title, playable: true);
}
