import 'package:anthos_app/domain/models/sync/transfer_progress.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer_status.freezed.dart';

/// Where the transfers of music files between this device and the server stand.
@freezed
abstract class TransferStatus with _$TransferStatus {
  const TransferStatus._();

  const factory TransferStatus({
    /// The files of this device, sent to the server.
    @Default(TransferProgress()) TransferProgress uploads,

    /// The files of the other devices, downloaded on this one.
    @Default(TransferProgress()) TransferProgress downloads,

    /// Title of the track being transferred, null when none is.
    String? currentTitle,
    @Default(false) bool isCurrentUpload,

    /// Why the transfers wait, written for the user: no Wi-Fi, server full...
    String? pauseReason,
  }) = _TransferStatus;

  bool get hasWaitingFiles =>
      uploads.hasWaitingFiles || downloads.hasWaitingFiles;

  int get failedCount => uploads.failedCount + downloads.failedCount;

  bool get isComplete => uploads.isComplete && downloads.isComplete;
}
