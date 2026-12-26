import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/repositories/library/library_editor.dart';
import 'package:anthos_app/domain/models/sync/transfer_progress.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';

/// Where the transfer of a music file stands.
enum _TransferStep { done, remaining, failed }

/// Sorts the music files of the library by the transfer they need. The files to transfer and the
/// numbers shown to the user come from the same rules: what remains is what will be transferred.
class TransferInventory {
  const TransferInventory({
    required this.library,
    required this.failedFingerprints,
  });

  final LibraryState library;

  /// The tracks whose file could not be transferred, not tried again before the next launch.
  final Set<String> failedFingerprints;

  /// The next file to send. The server only accepts the file of a track it knows: the ones found
  /// since the last synchronisation wait for the next one.
  Track? findNextUpload() {
    return library.tracks.values
        .where((track) => track.isKnownByServer)
        .where((track) => _uploadStepOf(track) == _TransferStep.remaining)
        .firstOrNull;
  }

  /// The next file to download.
  Track? findNextDownload() {
    return library.tracks.values
        .where((track) => _downloadStepOf(track) == _TransferStep.remaining)
        .firstOrNull;
  }

  TransferProgress countUploads({required bool isEnabled}) {
    return _countFiles(_uploadStepOf, isEnabled: isEnabled);
  }

  TransferProgress countDownloads({required bool isEnabled}) {
    return _countFiles(_downloadStepOf, isEnabled: isEnabled);
  }

  TransferProgress _countFiles(
    _TransferStep? Function(Track track) stepOf, {
    required bool isEnabled,
  }) {
    final countByStep = {for (final step in _TransferStep.values) step: 0};

    for (final track in library.tracks.values) {
      final step = stepOf(track);
      if (step == null) continue;

      countByStep.update(step, (count) => count + 1);
    }

    return TransferProgress(
      isEnabled: isEnabled,
      doneCount: countByStep[_TransferStep.done]!,
      remainingCount: countByStep[_TransferStep.remaining]!,
      failedCount: countByStep[_TransferStep.failed]!,
    );
  }

  /// Where the sending of a file stands, null when the file is not one to send.
  _TransferStep? _uploadStepOf(Track track) {
    final isFileToSend = track.isStoredOnDevice && !_comesFromServer(track);
    if (!isFileToSend || track.isDeleted) return null;
    if (track.isUploaded) return _TransferStep.done;

    final isTooLarge = track.fileSize > Constantes.maximumUploadedFileSize;
    return isTooLarge || _hasFailed(track)
        ? _TransferStep.failed
        : _TransferStep.remaining;
  }

  /// Where the download of a file stands, null when the file is not one to download.
  _TransferStep? _downloadStepOf(Track track) {
    if (!_comesFromServer(track) || track.isDeleted) return null;
    if (track.isStoredOnDevice) return _TransferStep.done;

    return _hasFailed(track) ? _TransferStep.failed : _TransferStep.remaining;
  }

  /// Whether this device gets the file from the server, already downloaded or not. The other files
  /// of the server are the ones this device sent, or that it held before another one sent them.
  bool _comesFromServer(Track track) {
    if (!track.isUploaded) return false;

    final localFile = library.localFilesByPath[track.localPath];
    return localFile == null || localFile.isDownloaded;
  }

  bool _hasFailed(Track track) {
    return failedFingerprints.contains(track.fingerprint);
  }
}
