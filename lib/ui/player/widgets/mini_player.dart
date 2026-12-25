import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/ui/tracks/favorite_button.dart';
import 'package:anthos_app/ui/core/ui/widgets/cover_image.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:anthos_app/ui/player/widgets/play_pause_button.dart';
import 'package:anthos_app/ui/player/widgets/playback_progress.dart';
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

class _MiniPlayerContent extends ConsumerWidget {
  const _MiniPlayerContent({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        FavoriteButton(track: track, size: 22),
        const PlayPauseButton(),
        IconButton(
          onPressed: ref.read(playbackControllerProvider).skipToNext,
          tooltip: 'Titre suivant',
          icon: const Icon(Icons.skip_next_rounded),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
