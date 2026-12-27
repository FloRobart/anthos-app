import 'dart:convert';

/// The pages of the application.
abstract final class AppRoutes {
  /* Main pages */
  static const String library = '/';
  static const String albums = '/albums';
  static const String artists = '/artists';
  static const String playlists = '/playlists';

  /* Details */
  static const String albumDetails = '/albums/:key';
  static String albumDetailsOf(String albumKey) =>
      '/albums/${encodeRouteKey(albumKey)}';

  static const String artistDetails = '/artists/:key';
  static String artistDetailsOf(String artistKey) =>
      '/artists/${encodeRouteKey(artistKey)}';

  static const String playlistDetails = '/playlists/:id';
  static String playlistDetailsOf(String playlistId) =>
      '/playlists/$playlistId';

  /* Playback */
  static const String player = '/player';
  static const String queue = '/queue';

  /* Settings */
  static const String settings = '/settings';
  static const String equalizer = '/settings/equalizer';
  static const String hiddenTracks = '/settings/hidden';
  static const String failedTransfers = '/settings/failed_transfers';

  /* Auth */
  static const String login = '/login';
  static const String codeEntry = '/code_entry';
}

/// Writes a key of the library in an address. The keys of the albums hold line breaks, and the
/// key of the tracks without artist is empty: base64 makes them all fit in an address.
String encodeRouteKey(String key) => base64Url.encode(utf8.encode('k$key'));

/// Reads a key written by [encodeRouteKey]. Null when the address was changed by hand.
String? decodeRouteKey(String? text) {
  if (text == null) return null;

  try {
    return utf8.decode(base64Url.decode(text)).substring(1);
  } on FormatException {
    return null;
  }
}
