/// Keys of the values kept in the SharedPreferences (the localStorage of the browser on the web).
class SharedPreferencesKeys {
  /* Auth */
  static const String userEmail = 'email';
  static const String loginToken = 'login_token';
  static const String jwtToken = 'jwt';

  /* The account the library of this device is synchronised with: kept after the session
     expires, so that the same account finds its library again, and no other account gets it */
  static const String libraryOwnerEmail = 'library_owner_email';

  /* Settings */
  static const String crossfadeMilliseconds = 'crossfade_milliseconds';
  static const String isEqualizerEnabled = 'is_equalizer_enabled';
  static const String equalizerGains = 'equalizer_gains';
  static const String isUploadEnabled = 'is_upload_enabled';
  static const String isDownloadEnabled = 'is_download_enabled';
  static const String areMeteredTransfersAllowed =
      'are_metered_transfers_allowed';
  static const String musicFolders = 'music_folders';
  static const String trackSort = 'track_sort';

  /* Playback: where it stopped, to start again there */
  static const String playbackSession = 'playback_session';
}
