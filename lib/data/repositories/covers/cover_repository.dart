import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/services/api/api_client.dart';
import 'package:anthos_app/data/services/covers/cover_memory_cache.dart';
import 'package:anthos_app/data/services/covers/cover_reader.dart';
import 'package:anthos_app/data/services/covers/cover_reader_factory.dart';
import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/sync/stream_token_service.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/utils/concurrency_limiter.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The sizes of the covers: small in the lists, large in the player.
enum CoverSize {
  small(Constantes.smallCoverSize),
  large(Constantes.largeCoverSize);

  const CoverSize(this.pixels);

  final int pixels;
}

/// Provides the [CoverRepository].
final coverRepositoryProvider = Provider<CoverRepository>((ref) {
  return CoverRepository(
    coverReader: createCoverReader(),
    streamTokenService: ref.read(streamTokenServiceProvider),
    dio: ref.read(dioProvider),
    deviceFiles: ref.read(deviceFilesProvider),
  );
});

/// The covers of the tracks: read in the files of the device, or received from the server, then
/// kept in memory.
class CoverRepository {
  CoverRepository({
    required this.coverReader,
    required this.streamTokenService,
    required this.dio,
    required this.deviceFiles,
  });

  final CoverReader coverReader;
  final StreamTokenService streamTokenService;
  final Dio dio;
  final DeviceFiles deviceFiles;

  final CoverMemoryCache _cache = CoverMemoryCache(
    maximumBytes: Constantes.coverMemoryCacheSize,
  );
  final ConcurrencyLimiter _limiter = ConcurrencyLimiter(maximumRunning: 4);
  final Map<String, Future<Uint8List?>> _pendingLoads = {};

  /// Whether the cover of [track] is in memory: [readCachedCover] then gives it without waiting.
  bool isCached(Track track, CoverSize size) {
    return _cache.contains(_buildKey(track, size));
  }

  /// The cover of [track] if it is in memory, null otherwise. Empty when the track has no cover.
  Uint8List? readCachedCover(Track track, CoverSize size) {
    return _cache.read(_buildKey(track, size));
  }

  /// Loads the cover of [track]. Null when it has none, or when it cannot be read now.
  Future<Uint8List?> loadCover(
    Track track,
    CoverSize size, {
    required bool canStream,
  }) async {
    final key = _buildKey(track, size);
    final cachedCover = _cache.read(key);
    if (cachedCover != null) return cachedCover.isEmpty ? null : cachedCover;

    /* The braces matter: "() => _pendingLoads.remove(key)" would return the load it removes, and
       the load would wait for itself forever */
    final cover = await (_pendingLoads[key] ??= _limiter
        .run(() => _readCover(track, size, canStream: canStream))
        .whenComplete(() {
          _pendingLoads.remove(key);
        }));

    return cover == null || cover.isEmpty ? null : cover;
  }

  /// The address of the cover for the notification and Android Auto: a file written from the
  /// cover of the device, or the address of the server. Null when the track has no cover.
  Future<Uri?> buildArtUri(Track track, {required bool canStream}) async {
    if (!track.isStoredOnDevice || !deviceFiles.isAvailable) {
      return _buildServerArtUri(track, canStream: canStream);
    }

    final cover = await loadCover(track, CoverSize.large, canStream: canStream);
    if (cover == null) return null;

    return Uri.file(await deviceFiles.writeCoverFile(track.fingerprint, cover));
  }

  /// Forgets the covers in memory, after a logout.
  void clear() => _cache.clear();

  Future<Uint8List?> _readCover(
    Track track,
    CoverSize size, {
    required bool canStream,
  }) async {
    try {
      final localPath = track.localPath;
      if (localPath != null && deviceFiles.isAvailable) {
        return _remember(
          track,
          size,
          await coverReader.readCover(localPath, size.pixels),
        );
      }

      if (!track.hasServerCover) return _remember(track, size, null);
      if (!canStream) return null;

      return _remember(track, size, await _downloadCover(track));
    } catch (error) {
      debugPrint('Failed to read the cover of ${track.fingerprint}: $error');
      return null;
    }
  }

  /// Keeps a cover in memory, or the absence of cover. Returns it.
  Uint8List? _remember(Track track, CoverSize size, Uint8List? cover) {
    _cache.write(_buildKey(track, size), cover ?? Uint8List(0));
    return cover;
  }

  Future<Uint8List?> _downloadCover(Track track) async {
    final coverUri = await streamTokenService.buildCoverUri(track.fingerprint);
    final response = await dio.getUri<List<int>>(
      coverUri,
      options: Options(
        responseType: ResponseType.bytes,
        extra: {'authenticated': false},
      ),
    );

    final bytes = response.data;
    return bytes == null ? null : Uint8List.fromList(bytes);
  }

  Future<Uri?> _buildServerArtUri(
    Track track, {
    required bool canStream,
  }) async {
    if (!track.hasServerCover || !canStream) return null;

    try {
      return await streamTokenService.buildCoverUri(track.fingerprint);
    } catch (error) {
      return null;
    }
  }

  String _buildKey(Track track, CoverSize size) {
    return '${track.fingerprint}@${size.pixels}';
  }
}
