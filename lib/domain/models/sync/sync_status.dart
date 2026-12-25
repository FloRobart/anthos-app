import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_status.freezed.dart';

enum SyncState { idle, running, failed }

/// Why the last synchronisation failed.
enum SyncFailure {
  /// The server could not be reached: no network, or the server is down.
  unreachable,

  /// The session ended: the user must log in again.
  sessionExpired,

  /// The server refused the changes, or answered with an error.
  refused,
}

/// Where the synchronisation of the library with the server stands.
@freezed
abstract class SyncStatus with _$SyncStatus {
  const factory SyncStatus({
    @Default(SyncState.idle) SyncState state,
    DateTime? lastSuccessAt,
    SyncFailure? failure,
  }) = _SyncStatus;
}
