import 'package:anthos_app/data/services/files/device_files.dart';
import 'package:anthos_app/data/services/sync/stream_token_service.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:just_audio/just_audio.dart';

/// Gives the audio of a track to the players: its file on this device, or else its file on the
/// server, read as it plays.
class TrackAudioSources {
  const TrackAudioSources({
    required this.streamTokenService,
    required this.deviceFiles,
  });

  final StreamTokenService streamTokenService;
  final DeviceFiles deviceFiles;

  Future<AudioSource> build(Track track) async {
    final localPath = track.localPath;
    if (localPath != null && deviceFiles.isAvailable) {
      return AudioSource.file(localPath);
    }

    return AudioSource.uri(
      await streamTokenService.buildTrackFileUri(track.fingerprint),
    );
  }
}
