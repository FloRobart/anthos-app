import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer_status.freezed.dart';

/// Where the transfers of music files between this device and the server stand.
@freezed
abstract class TransferStatus with _$TransferStatus {
  const TransferStatus._();

  const factory TransferStatus({
    @Default(0) int pendingUploadCount,
    @Default(0) int pendingDownloadCount,

    /// Title of the track being transferred, null when none is.
    String? currentTitle,
    @Default(false) bool isCurrentUpload,

    /// Why the transfers wait, written for the user: no Wi-Fi, server full...
    String? pauseReason,
  }) = _TransferStatus;

  bool get isIdle => currentTitle == null;
}
