import 'package:anthos_app/domain/models/sync/failed_transfer.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer_progress.freezed.dart';

/// How far the transfers of music files are, one way: to the server, or from it.
@freezed
abstract class TransferProgress with _$TransferProgress {
  const TransferProgress._();

  const factory TransferProgress({
    /// Whether the user allows these transfers, in the settings.
    @Default(true) bool isEnabled,

    /// The files already transferred, during this launch or a former one.
    @Default(0) int doneCount,

    /// The files still to transfer.
    @Default(0) int remainingCount,

    /// The files that could not be transferred: refused by the server, too large or unreadable.
    /// Counted among the remaining ones, they would keep them from ever reaching zero.
    @Default(<FailedTransfer>[]) List<FailedTransfer> failedTransfers,
  }) = _TransferProgress;

  int get failedCount => failedTransfers.length;

  int get totalCount => doneCount + remainingCount + failedCount;

  bool get isComplete => doneCount == totalCount;

  bool get hasWaitingFiles => isEnabled && remainingCount > 0;
}
