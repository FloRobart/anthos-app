import 'dart:collection';
import 'dart:typed_data';

/// Keeps the covers read last in memory, up to a number of bytes: the oldest one read leaves first.
/// A track without cover is kept as an empty image, so that its file is not read again.
class CoverMemoryCache {
  CoverMemoryCache({required this.maximumBytes});

  final int maximumBytes;

  /* A LinkedHashMap keeps the order of insertion: an entry read is put back at the end */
  final LinkedHashMap<String, Uint8List> _coversByKey = LinkedHashMap();
  int _usedBytes = 0;

  bool contains(String key) => _coversByKey.containsKey(key);

  /// The cover of [key], null when it is not in memory.
  Uint8List? read(String key) {
    final cover = _coversByKey.remove(key);
    if (cover == null) return null;

    _coversByKey[key] = cover;
    return cover;
  }

  void write(String key, Uint8List cover) {
    final previousCover = _coversByKey.remove(key);
    _usedBytes -= previousCover?.length ?? 0;

    _coversByKey[key] = cover;
    _usedBytes += cover.length;
    _removeOldestCovers();
  }

  void clear() {
    _coversByKey.clear();
    _usedBytes = 0;
  }

  void _removeOldestCovers() {
    while (_usedBytes > maximumBytes && _coversByKey.length > 1) {
      final oldestKey = _coversByKey.keys.first;
      _usedBytes -= _coversByKey.remove(oldestKey)!.length;
    }
  }
}
