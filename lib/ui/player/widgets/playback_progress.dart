import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/data/services/audio/playback_engine.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Follows the position of the playback. Only the widgets of the position are rebuilt as it moves,
/// not the whole player.
abstract class _PositionState<T extends ConsumerStatefulWidget>
    extends ConsumerState<T> {
  late final PlaybackEngine engine = ref
      .read(playbackControllerProvider)
      .engine;
  late final Stream<Duration> positions = engine.positionChanges;
}

/// The thin bar of the mini player.
class PlaybackProgressBar extends ConsumerStatefulWidget {
  const PlaybackProgressBar({super.key});

  @override
  ConsumerState<PlaybackProgressBar> createState() =>
      _PlaybackProgressBarState();
}

class _PlaybackProgressBarState extends _PositionState<PlaybackProgressBar> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: positions,
      builder: (_, snapshot) {
        final duration = engine.duration ?? Duration.zero;
        final position = snapshot.data ?? Duration.zero;
        final progress = duration.inMilliseconds <= 0
            ? 0.0
            : position.inMilliseconds / duration.inMilliseconds;

        return LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          minHeight: 2,
        );
      },
    );
  }
}

/// The slider of the player, with the position and the length of the track.
class PlaybackSeekBar extends ConsumerStatefulWidget {
  const PlaybackSeekBar({super.key});

  @override
  ConsumerState<PlaybackSeekBar> createState() => _PlaybackSeekBarState();
}

class _PlaybackSeekBarState extends _PositionState<PlaybackSeekBar> {
  /// The position under the finger while the user drags the slider.
  double? _draggedMilliseconds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return StreamBuilder<Duration>(
      stream: positions,
      builder: (_, snapshot) {
        final duration = engine.duration ?? Duration.zero;
        final maximum = duration.inMilliseconds.toDouble();
        final position = snapshot.data ?? Duration.zero;
        final shownMilliseconds =
            (_draggedMilliseconds ?? position.inMilliseconds.toDouble()).clamp(
              0.0,
              maximum <= 0 ? 0.0 : maximum,
            );

        return Column(
          children: [
            Slider(
              value: shownMilliseconds,
              max: maximum <= 0 ? 1 : maximum,
              onChanged: maximum <= 0
                  ? null
                  : (value) => setState(() => _draggedMilliseconds = value),
              onChangeEnd: (value) => _seek(value),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatTrackDuration(
                      Duration(milliseconds: shownMilliseconds.round()),
                    ),
                    style: mutedStyle,
                  ),
                  Text(formatTrackDuration(duration), style: mutedStyle),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _seek(double milliseconds) async {
    await ref
        .read(playbackControllerProvider)
        .seek(Duration(milliseconds: milliseconds.round()));
    if (mounted) setState(() => _draggedMilliseconds = null);
  }
}
