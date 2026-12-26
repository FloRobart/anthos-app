import 'package:anthos_app/domain/models/playback/playback_repeat_mode.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'queue_snapshot.freezed.dart';

/// The queue of the playback at one moment, as the screens show it.
@freezed
abstract class QueueSnapshot with _$QueueSnapshot {
  const factory QueueSnapshot({
    @Default(PlaybackSource.library()) PlaybackSource source,
    @Default(true) bool isShuffleEnabled,
    @Default(PlaybackRepeatMode.off) PlaybackRepeatMode repeatMode,
    String? currentFingerprint,

    /// The tracks the user asked to play next, before the ones of the source.
    @Default(<String>[]) List<String> upNextFingerprints,

    /// The tracks of "À suivre" put back there by the button "previous". The user did not ask for
    /// them: they leave "À suivre" when another source starts.
    @Default(<String>[]) List<String> rewoundFingerprints,

    /// The track of the source chosen to follow, drawn in advance so that it starts without delay.
    String? nextSourceFingerprint,

    /// The last track played from the source, not from "À suivre": the playback in order goes on
    /// after it, as if the tracks of "À suivre" had been slipped in.
    String? lastSourceFingerprint,

    /// The tracks played, the latest last.
    @Default(<String>[]) List<String> historyFingerprints,
  }) = _QueueSnapshot;
}
