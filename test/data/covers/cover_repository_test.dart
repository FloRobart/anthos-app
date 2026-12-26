import 'dart:typed_data';

import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/data/services/covers/cover_reader.dart';
import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/sync/stream_token_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_library.dart';

/* A cover is read in a few milliseconds: past this delay, its reading never ends */
const Duration _readingTimeout = Duration(seconds: 2);

void main() {
  final track = buildTestTrack('a');
  final coverBytes = Uint8List.fromList([1, 2, 3]);

  test('gives the cover to the first one that asks for it, then keeps it in memory', () async {
    final repository = _buildRepository(_FakeCoverReader(coverBytes));

    final cover = await repository
        .loadCover(track, CoverSize.small, canStream: false)
        .timeout(_readingTimeout);

    expect(cover, coverBytes);
    expect(repository.readCachedCover(track, CoverSize.small), coverBytes);
  });

  test(
    'reads the file once when a cover is asked for twice at the same time',
    () async {
      final coverReader = _FakeCoverReader(coverBytes);
      final repository = _buildRepository(coverReader);

      final covers = await Future.wait([
        repository.loadCover(track, CoverSize.small, canStream: false),
        repository.loadCover(track, CoverSize.small, canStream: false),
      ]).timeout(_readingTimeout);

      expect(covers, [coverBytes, coverBytes]);
      expect(coverReader.readCount, 1);
    },
  );

  test('remembers that a track has no cover', () async {
    final coverReader = _FakeCoverReader(null);
    final repository = _buildRepository(coverReader);

    for (var reading = 0; reading < 2; reading++) {
      final cover = await repository
          .loadCover(track, CoverSize.small, canStream: false)
          .timeout(_readingTimeout);
      expect(cover, isNull);
    }

    expect(coverReader.readCount, 1);
  });
}

CoverRepository _buildRepository(CoverReader coverReader) {
  return CoverRepository(
    coverReader: coverReader,
    streamTokenService: _UnusedStreamTokenService(),
    dio: Dio(),
    deviceFiles: _AvailableDeviceFiles(),
  );
}

/// Gives the same cover for every file, and counts the files it reads.
class _FakeCoverReader implements CoverReader {
  _FakeCoverReader(this._cover);

  final Uint8List? _cover;
  int readCount = 0;

  @override
  Future<Uint8List?> readCover(String path, int maximumSize) async {
    readCount++;
    return _cover;
  }
}

class _AvailableDeviceFiles implements DeviceFiles {
  @override
  bool get isAvailable => true;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}

/// The covers of the tests come from the device: the server is never asked for one.
class _UnusedStreamTokenService implements StreamTokenService {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}
