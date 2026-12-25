import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/ui/tracks/source_play_buttons.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:flutter/material.dart';

/// The top of an album, an artist or a playlist: its picture, its name, what it holds, and the
/// buttons that play it.
class CollectionHeader extends StatelessWidget {
  const CollectionHeader({
    super.key,
    required this.picture,
    required this.title,
    required this.subtitle,
    required this.tracks,
    required this.source,
  });

  final Widget picture;
  final String title;
  final String? subtitle;
  final List<Track> tracks;
  final PlaybackSource source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = this.subtitle;
    final totalDuration = tracks.fold(
      Duration.zero,
      (total, track) => total + track.duration,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: [
          picture,
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          if (subtitle != null)
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            '${pluralize(tracks.length, 'titre', 'titres')} · ${formatTotalDuration(totalDuration)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SourcePlayButtons(source: source, isEnabled: tracks.isNotEmpty),
        ],
      ),
    );
  }
}
