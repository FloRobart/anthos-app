/// Where a scan of the music of the device stands.
class ScanProgress {
  const ScanProgress({required this.readFileCount, required this.newFileCount});

  const ScanProgress.idle() : readFileCount = 0, newFileCount = 0;

  /// New or changed files read so far.
  final int readFileCount;

  /// New or changed files found by the scan, to read.
  final int newFileCount;
}
