import 'dart:io';
import 'dart:typed_data';

/* Bytes read at the start of a file: enough for the longest signature, "RIFF....WAVE" */
const int _headerSize = 12;

/// Whether the file at [path] only has the extension of a music file: some applications give one to
/// their backups. A file with a [duration] was already read as music, and is not opened again.
/// A file that cannot be opened is not judged.
bool isFakeAudioFile(String path, {required Duration duration}) {
  if (duration > Duration.zero) return false;

  try {
    return !hasAudioSignature(_readHeader(path));
  } on FileSystemException {
    return false;
  }
}

/// Whether [header], the first bytes of a file, are the ones of a music format. The extension is
/// not compared with the format: a music file with the wrong extension stays a music file.
bool hasAudioSignature(Uint8List header) {
  final isWav =
      _hasTextAt(header, 8, 'WAVE') &&
      (_hasTextAt(header, 0, 'RIFF') || _hasTextAt(header, 0, 'RF64'));

  return isWav ||
      _hasTextAt(header, 0, 'ID3') ||
      _hasTextAt(header, 0, 'fLaC') ||
      _hasTextAt(header, 0, 'OggS') ||
      _hasTextAt(header, 0, 'ADIF') ||
      _hasTextAt(header, 4, 'ftyp') ||
      _isWebm(header) ||
      _isMpegFrame(header);
}

Uint8List _readHeader(String path) {
  final file = File(path).openSync();

  try {
    return file.readSync(_headerSize);
  } finally {
    file.closeSync();
  }
}

bool _hasTextAt(Uint8List header, int offset, String text) {
  if (header.length < offset + text.length) return false;

  return String.fromCharCodes(header, offset, offset + text.length) == text;
}

bool _isWebm(Uint8List header) {
  return header.length >= 4 &&
      header[0] == 0x1A &&
      header[1] == 0x45 &&
      header[2] == 0xDF &&
      header[3] == 0xA3;
}

/// Whether the file starts with a frame of an MP3 or AAC file without tags: eleven bits set to 1.
bool _isMpegFrame(Uint8List header) {
  if (header.length < 2) return false;

  final startsWithFrame = header[0] == 0xFF && (header[1] & 0xE0) == 0xE0;

  /* Layer I is neither MP3 nor AAC, and its bits are also the ones that start a UTF-16 text */
  final isLayerOne = (header[1] & 0x06) == 0x06;

  return startsWithFrame && !isLayerOne;
}
