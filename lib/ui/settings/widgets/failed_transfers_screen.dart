import 'package:anthos_app/domain/models/library/track_ordering.dart';
import 'package:anthos_app/domain/models/sync/failed_transfer.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/ui/core/ui/widgets/cover_image.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The tracks whose music file could not be downloaded or sent, each with the reason.
class FailedTransfersScreen extends ConsumerWidget {
  const FailedTransfersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(transferStatusProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Musiques en échec')),
      body: status.failedCount == 0
          ? const EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: 'Aucune musique en échec',
              message: 'Les musiques qui n\'ont pas pu être téléchargées ou envoyées apparaissent ici.',
            )
          : CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: _RetryNotice()),
                ..._buildSection(
                  title: 'Téléchargement',
                  failedTransfers: status.downloads.failedTransfers,
                ),
                ..._buildSection(
                  title: 'Envoi',
                  failedTransfers: status.uploads.failedTransfers,
                ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
              ],
            ),
    );
  }

  /// The failures of one way under their title, nothing when there is none.
  List<Widget> _buildSection({
    required String title,
    required List<FailedTransfer> failedTransfers,
  }) {
    if (failedTransfers.isEmpty) return const [];

    final sortedTransfers = [...failedTransfers]
      ..sort((first, second) => compareByTitle(first.track, second.track));

    return [
      SliverToBoxAdapter(child: _SectionTitle(title: title)),
      SliverList.builder(
        itemCount: sortedTransfers.length,
        itemBuilder: (_, index) {
          return _FailedTransferTile(failedTransfer: sortedTransfers[index]);
        },
      ),
    ];
  }
}

/// Tells the user when the files are tried again.
class _RetryNotice extends StatelessWidget {
  const _RetryNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Text(
        'Un nouvel essai a lieu à chaque démarrage de l\'application, sauf pour les fichiers trop '
        'volumineux.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// A track with the reason of its failure. The texts that identify it are never replaced by the
/// reason: the user looks for the track first.
class _FailedTransferTile extends StatelessWidget {
  const _FailedTransferTile({required this.failedTransfer});

  final FailedTransfer failedTransfer;

  @override
  Widget build(BuildContext context) {
    final track = failedTransfer.track;

    return ListTile(
      leading: CoverImage(track: track, dimension: 46),
      title: Text(track.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            track.displayArtistAndAlbum,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            failedTransfer.failure.label,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ),
    );
  }
}
