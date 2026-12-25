import 'package:anthos_app/domain/models/tracks/track_sort.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';

/// The settings of the application, kept on this device only.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    /// Time during which a track fades out while the next one fades in. Zero: no crossfade.
    @Default(Duration.zero) Duration crossfade,

    /* Equalizer (Android): the gain of each band, in decibels */
    @Default(false) bool isEqualizerEnabled,
    @Default(<double>[]) List<double> equalizerGains,

    /* Music files of the account: sent to the server, and received from the other devices */
    @Default(true) bool isUploadEnabled,
    @Default(true) bool isDownloadEnabled,

    /// Whether the music files are transferred over the mobile data, not only over Wi-Fi.
    @Default(false) bool areMeteredTransfersAllowed,

    /// Folders of the computer holding music. Null until the user chooses: the music folder of
    /// the system is scanned then.
    List<String>? musicFolders,

    @Default(TrackSort.title) TrackSort trackSort,
  }) = _AppSettings;
}
