import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/playback/queue_snapshot.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_actions_sheet.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_tile.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:anthos_app/ui/player/view_models/source_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The queue: the current track, the tracks the user asked for next ("À suivre"), which can be
/// moved and removed, then the track of the source that follows.
class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(queueSnapshotProvider);
    final library = ref.watch(playableLibraryProvider);
    final controller = ref.read(playbackControllerProvider);

    /* Every entry is listed, so that the indexes are the ones of the queue: a track that cannot
       be played anymore stays until the queue removes it */
    final upNextFingerprints = queue.upNextFingerprints;

    return Scaffold(
      appBar: AppBar(
        title: const Text('File d\'attente'),
        actions: [
          if (upNextFingerprints.isNotEmpty)
            TextButton(
              onPressed: controller.clearUpNext,
              child: const Text('Tout effacer'),
            ),
        ],
      ),
      body: ReorderableListView.builder(
        header: _CurrentSection(queue: queue, library: library),
        footer: _NextSourceSection(queue: queue, library: library),
        buildDefaultDragHandles: false,
        itemExtent: trackTileHeight,
        itemCount: upNextFingerprints.length,
        onReorderItem: controller.moveInUpNext,
        itemBuilder: (_, index) => _UpNextTile(
          key: ValueKey('$index-${upNextFingerprints[index]}'),
          fingerprint: upNextFingerprints[index],
          track: library.track(upNextFingerprints[index]),
          index: index,
        ),
      ),
    );
  }
}

class _UpNextTile extends ConsumerWidget {
  const _UpNextTile({
    super.key,
    required this.fingerprint,
    required this.track,
    required this.index,
  });

  final String fingerprint;

  /// Null when the library does not know the track anymore.
  final Track? track;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(playbackControllerProvider);
    final track = this.track;
    final dragHandle = ReorderableDragStartListener(
      index: index,
      child: const Padding(
        padding: EdgeInsets.all(8),
        child: Icon(Icons.drag_handle_rounded),
      ),
    );

    return Dismissible(
      key: ValueKey('dismiss-$index-$fingerprint'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => controller.removeFromUpNext(index),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Theme.of(context).colorScheme.errorContainer,
        child: const Icon(Icons.delete_outline_rounded),
      ),
      child: track == null
          ? ListTile(
              leading: const Icon(Icons.music_off_outlined),
              title: const Text('Titre indisponible'),
              trailing: dragHandle,
            )
          : TrackTile(
              track: track,
              onTap: () => controller.jumpToUpNext(index),
              onMoreTap: () => showTrackActions(context, ref, track),
              trailing: dragHandle,
            ),
    );
  }
}

class _CurrentSection extends ConsumerWidget {
  const _CurrentSection({required this.queue, required this.library});

  final QueueSnapshot queue;
  final PlayableLibrary library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFingerprint = queue.currentFingerprint;
    final currentTrack = currentFingerprint == null
        ? null
        : library.playableTrack(currentFingerprint);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'En cours'),
        if (currentTrack != null)
          TrackTile(
            track: currentTrack,
            onTap: () {},
            onMoreTap: () => showTrackActions(context, ref, currentTrack),
          ),
        if (queue.upNextFingerprints.isNotEmpty)
          const _SectionTitle(title: 'À suivre'),
      ],
    );
  }
}

class _NextSourceSection extends ConsumerWidget {
  const _NextSourceSection({required this.queue, required this.library});

  final QueueSnapshot queue;
  final PlayableLibrary library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final nextFingerprint = queue.nextSourceFingerprint;
    final nextTrack = nextFingerprint == null
        ? null
        : library.playableTrack(nextFingerprint);
    final sourceName = describePlaybackSource(queue.source, library);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'Ensuite, depuis $sourceName'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            queue.isShuffleEnabled
                ? 'Chaque titre est tiré au hasard, selon sa fréquence. Le suivant est déjà choisi :'
                : 'Les titres suivent leur ordre.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (nextTrack != null)
          TrackTile(
            track: nextTrack,
            onTap: () =>
                ref.read(trackActionsProvider).play(nextTrack, queue.source),
            onMoreTap: () => showTrackActions(context, ref, nextTrack),
          ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
