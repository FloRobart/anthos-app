import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/repositories/library/library_editor.dart';
import 'package:anthos_app/domain/models/sync/failed_transfer.dart';
import 'package:anthos_app/domain/models/sync/transfer_progress.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';

/// Where the transfer of a music file stands.
enum _TransferStep { done, remaining, failed }

/// Sorts the music files of the library by the transfer they need. The files to transfer and the
/// numbers shown to the user come from the same rules: what remains is what will be transferred.
class TransferInventory {
  const TransferInventory({
    required this.library,
    required this.failuresByFingerprint,
  });

  final LibraryState library;

  /// Why the file of some tracks could not be transferred: they are not tried again before the
  /// next launch.
  final Map<String, TransferFailure> failuresByFingerprint;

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
    var doneCount = 0;
    var remainingCount = 0;
    final failedTransfers = <FailedTransfer>[];

    for (final track in library.tracks.values) {
      switch (stepOf(track)) {
        case null:
          continue;
        case _TransferStep.done:
          doneCount++;
        case _TransferStep.remaining:
          remainingCount++;
        case _TransferStep.failed:
          failedTransfers.add(
            FailedTransfer(track: track, failure: _failureOf(track)!),
          );
      }
    }

    return TransferProgress(
      isEnabled: isEnabled,
      doneCount: doneCount,
      remainingCount: remainingCount,
      failedTransfers: failedTransfers,
    );
  }

  /// Where the sending of a file stands, null when the file is not one to send.
  _TransferStep? _uploadStepOf(Track track) {
    final isFileToSend = track.isStoredOnDevice && !_comesFromServer(track);
    if (!isFileToSend || track.isDeleted) return null;
    if (track.isUploaded) return _TransferStep.done;

    return _failureOf(track) == null
        ? _TransferStep.remaining
        : _TransferStep.failed;
  }

  /// Where the download of a file stands, null when the file is not one to download.
  _TransferStep? _downloadStepOf(Track track) {
    if (!_comesFromServer(track) || track.isDeleted) return null;
    if (track.isStoredOnDevice) return _TransferStep.done;

    return _failureOf(track) == null
        ? _TransferStep.remaining
        : _TransferStep.failed;
  }

  /// Whether this device gets the file from the server, already downloaded or not. The other files
  /// of the server are the ones this device sent, or that it held before another one sent them.
  bool _comesFromServer(Track track) {
    if (!track.isUploaded) return false;

    final localFile = library.localFilesByPath[track.localPath];
    return localFile == null || localFile.isDownloaded;
  }

  /// Why the file of a track cannot be transferred, null when nothing prevents it.
  TransferFailure? _failureOf(Track track) {
    /* Only a file to send is on the device: the limit is the one of the files the server accepts */
    final isTooLargeToSend =
        track.isStoredOnDevice &&
        track.fileSize > Constantes.maximumUploadedFileSize;
    if (isTooLargeToSend) return TransferFailure.tooLarge;

    return failuresByFingerprint[track.fingerprint];
  }
}
