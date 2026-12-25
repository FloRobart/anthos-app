import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/domain/models/library/library_grouping.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/ui/tracks/favorite_button.dart';
import 'package:anthos_app/ui/core/ui/tracks/frequency_panel.dart';
import 'package:anthos_app/ui/core/ui/widgets/cover_image.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:anthos_app/ui/player/view_models/source_label.dart';
import 'package:anthos_app/ui/player/widgets/play_pause_button.dart';
import 'package:anthos_app/ui/player/widgets/playback_mode_buttons.dart';
import 'package:anthos_app/ui/player/widgets/playback_progress.dart';
import 'package:anthos_app/ui/player/widgets/sleep_timer_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/* Width from which the cover goes beside the controls */
const double _wideScreenWidth = 760;

/// The player: the cover, the position, the controls and the frequency of the current track.
class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  /// Goes back under the player. Opened from its address, on the web, it has nothing under it.
  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }

    context.go(AppRoutes.library);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => _close(context),
          tooltip: 'Fermer le lecteur',
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
        ),
        title: const _SourceTitle(),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.queue),
            tooltip: 'File d\'attente',
            icon: const Icon(Icons.queue_music_rounded),
          ),
          if (track != null) _PlayerMenu(track: track),
        ],
      ),
      body: track == null
          ? const EmptyState(
              icon: Icons.music_off_outlined,
              title: 'Aucune lecture',
              message: 'Choisissez un titre, ou lancez la lecture aléatoire depuis vos musiques.',
            )
          : SafeArea(child: _PlayerBody(track: track)),
    );
  }
}

class _PlayerBody extends StatelessWidget {
  const _PlayerBody({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final isWide = constraints.maxWidth >= _wideScreenWidth;
        final coverSize = isWide
            ? (constraints.maxHeight - 48).clamp(200.0, 420.0)
            : (constraints.maxWidth - 64).clamp(160.0, 380.0);
        final cover = Hero(
          tag: 'current-cover',
          child: CoverImage(
            track: track,
            dimension: coverSize,
            size: CoverSize.large,
            borderRadius: 24,
          ),
        );

        if (isWide) {
          /* A phone held sideways is wide but short: the controls scroll */
          return Row(
            children: [
              Expanded(child: Center(child: cover)),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: _PlayerControls(track: track),
                  ),
                ),
              ),
            ],
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          child: Column(
            children: [
              cover,
              const SizedBox(height: 24),
              _PlayerControls(track: track),
            ],
          ),
        );
      },
    );
  }
}

class _PlayerControls extends ConsumerWidget {
  const _PlayerControls({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final controller = ref.read(playbackControllerProvider);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            title: Text(
              track.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall,
            ),
            subtitle: Text(
              track.displayArtist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
            trailing: FavoriteButton(track: track, size: 28),
          ),
          const PlaybackSeekBar(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const ShuffleButton(),
              IconButton(
                onPressed: controller.skipToPrevious,
                tooltip: 'Titre précédent',
                iconSize: 36,
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              const PlayPauseButton(isLarge: true),
              IconButton(
                onPressed: controller.skipToNext,
                tooltip: 'Titre suivant',
                iconSize: 36,
                icon: const Icon(Icons.skip_next_rounded),
              ),
              const RepeatButton(),
            ],
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                child: FrequencyPanel(track: track),
              ),
            ),
          ),
          const _SleepTimerLine(),
        ],
      ),
    );
  }
}

/// "Lecture depuis" and the name of what plays.
class _SourceTitle extends ConsumerWidget {
  const _SourceTitle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final source = ref.watch(
      queueSnapshotProvider.select((queue) => queue.source),
    );
    final library = ref.watch(playableLibraryProvider);

    return Column(
      children: [
        Text(
          'LECTURE DEPUIS',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 1.2,
          ),
        ),
        Text(
          describePlaybackSource(source, library),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall,
        ),
      ],
    );
  }
}

/// When the sleep timer pauses the playback, if it is on.
class _SleepTimerLine extends ConsumerWidget {
  const _SleepTimerLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleepTimer = ref.watch(sleepTimerStateProvider);
    final endsAt = sleepTimer.endsAt;
    if (!sleepTimer.isActive) return const SizedBox.shrink();

    final text = endsAt == null
        ? 'Pause à la fin du titre'
        : 'Pause à ${DateFormat.Hm().format(endsAt)}';

    return TextButton.icon(
      onPressed: () => showSleepTimerSheet(context),
      icon: const Icon(Icons.bedtime_outlined),
      label: Text(text),
    );
  }
}

enum _PlayerAction { sleepTimer, openAlbum, openArtist }

class _PlayerMenu extends StatelessWidget {
  const _PlayerMenu({required this.track});

  final Track track;

  void _run(BuildContext context, _PlayerAction action) {
    switch (action) {
      case _PlayerAction.sleepTimer:
        showSleepTimerSheet(context);
      /* Closes the player: the page opens in the tab of the albums or of the artists */
      case _PlayerAction.openAlbum:
        context.go(AppRoutes.albumDetailsOf(buildAlbumKey(track)));
      case _PlayerAction.openArtist:
        context.go(AppRoutes.artistDetailsOf(buildArtistKey(track)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_PlayerAction>(
      tooltip: 'Plus d\'actions',
      onSelected: (action) => _run(context, action),
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: _PlayerAction.sleepTimer,
          child: Text('Minuterie de sommeil'),
        ),
        if (track.album != null)
          const PopupMenuItem(
            value: _PlayerAction.openAlbum,
            child: Text('Voir l\'album'),
          ),
        const PopupMenuItem(
          value: _PlayerAction.openArtist,
          child: Text('Voir l\'artiste'),
        ),
      ],
    );
  }
}
