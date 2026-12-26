import 'package:audio_service_platform_interface/audio_service_platform_interface.dart';
import 'package:audio_service_platform_interface/method_channel_audio_service.dart';

/// Gives the versions of the current track to Android one after the other. audio_service sends each
/// of them from a thread of its own: the title and, just after it, its cover may otherwise arrive in
/// the wrong order. The notification would then lose the cover, or keep the former title.
class OrderedAudioServicePlatform extends MethodChannelAudioService {
  Future<void> _lastItemSent = Future.value();

  @override
  Future<void> setMediaItem(SetMediaItemRequest request) {
    final itemSent = _lastItemSent.then((_) => super.setMediaItem(request));

    /* The caller handles the error: the next versions are sent all the same */
    _lastItemSent = itemSent.catchError((_) {});
    return itemSent;
  }
}
