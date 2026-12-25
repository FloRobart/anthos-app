/// Constants of the application. The limits are the ones of the API (anthos-api), so that the
/// application never sends what the API would refuse.
class Constantes {
  /* Random playback: no track takes more than this share of the chances, so that a track pushed
     to the maximum still leaves room for the others */
  static const double maximumTrackProbability = 0.30;

  /* Plays: a track counts as played once listened to for this long, or until its end */
  static const Duration playCountThreshold = Duration(seconds: 30);

  /* Previous button: after this time in the track, it starts the track again instead */
  static const Duration restartTrackThreshold = Duration(seconds: 3);

  /* Tracks kept in the history of the playback, for the "previous" button */
  static const int maximumHistoryLength = 200;

  /* Crossfade between two tracks: off by default */
  static const Duration maximumCrossfade = Duration(seconds: 12);

  /* Playback paused for this long stops, which removes its notification */
  static const Duration pausedPlaybackTimeout = Duration(minutes: 15);

  /* Playlists */
  static const int maximumPlaylistNameLength = 200;

  /* Login: the code sent by email by FlorAccess, made of capital letters and digits */
  static const int loginCodeLength = 6;

  /* Synchronisation: the rows sent at most in one request, and received in one page */
  static const int maximumPushedTracks = 500;
  static const int maximumPushedPlaylists = 500;
  static const int maximumPushedPlaylistEntries = 2000;
  static const int pulledChangesPageSize = 1000;

  /* Synchronisation after a change: it waits for the following changes, to send them together */
  static const Duration synchronisationDelay = Duration(seconds: 5);

  /* Time spent out of the application after which the device is scanned and synchronised again */
  static const Duration refreshDelay = Duration(minutes: 5);

  /* Largest music file the API accepts: 512 MiB */
  static const int maximumUploadedFileSize = 512 * 1024 * 1024;

  /* Access to the music files of the server: renewed this long before it expires */
  static const Duration streamTokenRenewalMargin = Duration(minutes: 30);

  /* Covers: the size of the small ones of the lists, and of the large one of the player, in pixels */
  static const int smallCoverSize = 192;
  static const int largeCoverSize = 768;

  /* Covers kept in memory, in bytes */
  static const int coverMemoryCacheSize = 48 * 1024 * 1024;

  /* Android Auto: the items of a folder, so that the screen of the car stays fast */
  static const int maximumAndroidAutoItems = 400;
}
