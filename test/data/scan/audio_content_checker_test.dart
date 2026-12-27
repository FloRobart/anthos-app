import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:anthos_app/data/services/scan/audio_content_checker.dart';
import 'package:flutter_test/flutter_test.dart';

/// The start of a file: texts and bytes one after the other.
Uint8List buildHeader(List<Object> parts) {
  return Uint8List.fromList([
    for (final part in parts)
      if (part is String) ...latin1.encode(part) else part as int,
  ]);
}

void main() {
  group('hasAudioSignature', () {
    final musicHeaders = <String, Uint8List>{
      'a WAV file': buildHeader(['RIFF', 1, 2, 3, 4, 'WAVE']),
      'a WAV file over 4 GiB': buildHeader([
        'RF64',
        255,
        255,
        255,
        255,
        'WAVE',
      ]),
      'an MP3 file with tags': buildHeader(['ID3', 4, 0, 0, 0, 0, 0, 0]),
      'an MP3 file without tags': buildHeader([0xFF, 0xFB, 0x90, 0x64]),
      'an AAC file': buildHeader([0xFF, 0xF1, 0x50, 0x80]),
      'an AAC file with an ADIF header': buildHeader(['ADIF', 0, 0]),
      'a FLAC file': buildHeader(['fLaC', 0, 0, 0, 34]),
      'an Ogg or Opus file': buildHeader(['OggS', 0, 2]),
      'an M4A file': buildHeader([0, 0, 0, 32, 'ftypM4A ']),
      'a WebM file': buildHeader([0x1A, 0x45, 0xDF, 0xA3]),
    };
    for (final MapEntry(key: name, value: header) in musicHeaders.entries) {
      test('accepts $name', () => expect(hasAudioSignature(header), isTrue));
    }

    final otherHeaders = <String, Uint8List>{
      'a ZIP archive': buildHeader(['PK', 3, 4, 20, 0, 0, 0, 8, 0]),
      'a SQLite database': buildHeader(['SQLite format 3']),
      'a JSON text': buildHeader(['{"playlists":[]}']),
      'a UTF-16 text': buildHeader([0xFF, 0xFE, 0x7B, 0x00]),
      'a RIFF file that is not a WAV': buildHeader([
        'RIFF',
        1,
        2,
        3,
        4,
        'AVI ',
      ]),
      'an empty file': Uint8List(0),
      'a file of one byte': buildHeader([0xFF]),
    };
    for (final MapEntry(key: name, value: header) in otherHeaders.entries) {
      test('refuses $name', () => expect(hasAudioSignature(header), isFalse));
    }
  });

  group('isFakeAudioFile', () {
    late Directory folder;

    setUp(
      () => folder = Directory.systemTemp.createTempSync('anthos_content_'),
    );
    tearDown(() => folder.deleteSync(recursive: true));

    String writeFile(List<Object> parts) {
      final file = File('${folder.path}/file.wav')
        ..writeAsBytesSync(buildHeader(parts));
      return file.path;
    }

    test('finds a backup named like a music file', () {
      final path = writeFile(['PK', 3, 4, 'the backup of an application']);

      expect(isFakeAudioFile(path, duration: Duration.zero), isTrue);
    });

    test('keeps a music file whose duration is unknown', () {
      final path = writeFile(['RIFF', 1, 2, 3, 4, 'WAVEfmt ']);

      expect(isFakeAudioFile(path, duration: Duration.zero), isFalse);
    });

    test('keeps a file already read as music, whatever its first bytes', () {
      final path = writeFile([0, 0, 0, 0]);

      expect(
        isFakeAudioFile(path, duration: const Duration(minutes: 3)),
        isFalse,
      );
    });

    test('does not judge a file that cannot be opened', () {
      final path = '${folder.path}/missing.wav';

      expect(isFakeAudioFile(path, duration: Duration.zero), isFalse);
    });
  });
}
