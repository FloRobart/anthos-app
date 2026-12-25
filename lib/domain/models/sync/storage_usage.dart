/// The space the music files of the user take on the server.
class StorageUsage {
  const StorageUsage({
    required this.usedBytes,
    required this.trackCount,
    required this.uploadedTrackCount,
    required this.quotaBytes,
  });

  final int usedBytes;
  final int trackCount;
  final int uploadedTrackCount;

  /// Null when the server sets no limit.
  final int? quotaBytes;
}
