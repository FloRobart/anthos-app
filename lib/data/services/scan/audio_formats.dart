/// The music files the application plays and the API accepts, by extension, with the type they
/// are sent as: the formats both the browsers and Android play.
const Map<String, String> audioMimeTypesByExtension = {
  'mp3': 'audio/mpeg',
  'flac': 'audio/flac',
  'ogg': 'audio/ogg',
  'oga': 'audio/ogg',
  'opus': 'audio/ogg',
  'm4a': 'audio/mp4',
  'aac': 'audio/aac',
  'wav': 'audio/wav',
  'webm': 'audio/webm',
};

/// The extension of a file name, in lower case and without its dot, empty when it has none.
String readFileExtension(String fileName) {
  final dotIndex = fileName.lastIndexOf('.');
  final separatorIndex = fileName.lastIndexOf(RegExp(r'[/\\]'));
  if (dotIndex < 0 || dotIndex < separatorIndex) return '';

  return fileName.substring(dotIndex + 1).toLowerCase();
}

bool isSupportedAudioFile(String path) {
  return audioMimeTypesByExtension.containsKey(readFileExtension(path));
}

/// The type of a music file, sent with it to the server.
String audioMimeTypeOf(String fileExtension) {
  return audioMimeTypesByExtension[fileExtension] ?? 'application/octet-stream';
}
