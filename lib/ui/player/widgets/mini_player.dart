import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/ui/tracks/favorite_button.dart';
import 'package:anthos_app/ui/core/ui/widgets/cover_image.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:anthos_app/ui/player/widgets/play_pause_button.dart';
import 'package:anthos_app/ui/player/widgets/playback_progress.dart';
import 'package:anthos_app/ui/player/widgets/skip_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The current track above the navigation: a tap opens the player.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider);
    if (track == null) return const SizedBox.shrink();

    return Material(
      color: AnthosColors.surface,
      child: InkWell(
        onTap: () => context.push(AppRoutes.player),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PlaybackProgressBar(),
            SizedBox(height: 64, child: _MiniPlayerContent(track: track)),
          ],
        ),
      ),
    );
  }
}

class _MiniPlayerContent extends StatelessWidget {
  const _MiniPlayerContent({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        const SizedBox(width: 12),
        Hero(
          tag: 'current-cover',
          child: CoverImage(track: track, dimension: 44),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                track.displayArtist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        _MiniPlayerButtons(track: track),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// The buttons, a little closer to each other than elsewhere: on a small phone, four buttons of
/// the usual width would leave almost no room for the title.
class _MiniPlayerButtons extends StatelessWidget {
  const _MiniPlayerButtons({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final buttonStyle =
        IconButtonTheme.of(context).style ?? const ButtonStyle();

    /* The empty tap stops the presses on a greyed out button, or between two buttons: they would
       otherwise reach the mini player, and open the player */
    return GestureDetector(
      onTap: () {},
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: buttonStyle.copyWith(
            visualDensity: const VisualDensity(horizontal: -1),
          ),
        ),
        child: Row(
          children: [
            FavoriteButton(track: track, size: 22),
            const SkipPreviousButton(),
            const PlayPauseButton(),
            const SkipNextButton(),
          ],
        ),
      ),
    );
  }
}
