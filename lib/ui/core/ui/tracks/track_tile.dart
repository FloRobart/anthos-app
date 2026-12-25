import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/ui/tracks/favorite_button.dart';
import 'package:anthos_app/ui/core/ui/tracks/weight_badge.dart';
import 'package:anthos_app/ui/core/ui/widgets/cover_image.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Height of a track in the lists: fixed, so that the lists of thousands of tracks scroll smoothly.
const double trackTileHeight = 64;

/// A track in a list: its cover or its number, its title and artist, its frequency, the heart,
/// and the menu of its actions.
class TrackTile extends ConsumerWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    required this.onMoreTap,
    this.trackNumber,
    this.subtitle,
    this.trailing,
  });

  final Track track;
  final VoidCallback onTap;
  final VoidCallback onMoreTap;

  /// Shown instead of the cover, in an album.
  final int? trackNumber;

  /// Shown instead of the artist and the album.
  final String? subtitle;

  /// Shown at the end of the tile: the handle that moves the track in a playlist.
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isCurrent = ref.watch(
      currentTrackProvider.select(
        (current) => current?.fingerprint == track.fingerprint,
      ),
    );

    return InkWell(
      onTap: onTap,
      onLongPress: onMoreTap,
      child: SizedBox(
        height: trackTileHeight,
        child: Row(
          children: [
            const SizedBox(width: 16),
            _buildLeading(theme, isCurrent),
            const SizedBox(width: 14),
            Expanded(child: _buildTexts(theme, isCurrent)),
            WeightBadge(level: track.weightLevel),
            FavoriteButton(track: track, size: 22),
            IconButton(
              onPressed: onMoreTap,
              tooltip: 'Plus d\'actions',
              icon: const Icon(Icons.more_vert_rounded),
            ),
            ?trailing,
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildLeading(ThemeData theme, bool isCurrent) {
    final trackNumber = this.trackNumber;
    if (trackNumber == null) return CoverImage(track: track, dimension: 46);

    return SizedBox(
      width: 32,
      child: isCurrent
          ? const Icon(Icons.graphic_eq_rounded, color: AnthosColors.magenta)
          : Text(
              '$trackNumber',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
    );
  }

  Widget _buildTexts(ThemeData theme, bool isCurrent) {
    final subtitle = this.subtitle ?? _buildDefaultSubtitle();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          track.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: isCurrent ? AnthosColors.magenta : null,
            fontWeight: isCurrent ? FontWeight.w600 : null,
          ),
        ),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  String _buildDefaultSubtitle() {
    final album = track.album;
    return album == null
        ? track.displayArtist
        : '${track.displayArtist} · $album';
  }
}
