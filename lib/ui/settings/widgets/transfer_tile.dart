import 'package:anthos_app/domain/models/sync/transfer_progress.dart';
import 'package:anthos_app/domain/models/sync/transfer_status.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/* The numbers are aligned with the texts of the tiles, after their icon */
const EdgeInsets _progressPadding = EdgeInsets.fromLTRB(56, 0, 24, 14);

/// The transfers of the music files: what they are doing, then for each way how many files are
/// done and how many are left. When some failed, it leads to their list.
class TransferTile extends ConsumerWidget {
  const TransferTile({super.key});

  String _describeActivity(TransferStatus status) {
    final currentTitle = status.currentTitle;
    if (currentTitle != null) {
      final action = status.isCurrentUpload ? 'Envoi' : 'Téléchargement';
      return '$action de ${quote(currentTitle)}';
    }

    if (status.hasWaitingFiles) {
      return status.pauseReason ?? 'En attente du serveur';
    }
    if (status.isComplete) return 'Toutes les musiques sont à jour';

    return 'Aucun transfert en cours';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(transferStatusProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        /* A screen reader reads the numbers with their title */
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                leading: const Icon(Icons.swap_vert_rounded),
                title: const Text('Fichiers de musique'),
                subtitle: Text(_describeActivity(status)),
              ),
              _TransferProgressRow(
                progress: status.uploads,
                wording: _TransferWording.upload,
              ),
              _TransferProgressRow(
                progress: status.downloads,
                wording: _TransferWording.download,
              ),
            ],
          ),
        ),
        if (status.failedCount > 0) const _FailedTransfersTile(),
      ],
    );
  }
}

/// Leads to the list of the tracks whose transfer failed.
class _FailedTransfersTile extends StatelessWidget {
  const _FailedTransfersTile();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.error_outline_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      title: const Text('Voir les musiques en échec'),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.push(AppRoutes.failedTransfers),
    );
  }
}

/// The words that tell the uploads from the downloads: their texts are otherwise the same.
enum _TransferWording {
  upload(noun: 'Envoi', verb: 'envoyer', participle: 'envoyée'),
  download(
    noun: 'Téléchargement',
    verb: 'télécharger',
    participle: 'téléchargée',
  );

  const _TransferWording({
    required this.noun,
    required this.verb,
    required this.participle,
  });

  final String noun;
  final String verb;

  /// Agrees with "musique", in the singular.
  final String participle;
}

/// The files done and left, one way.
class _TransferProgressRow extends StatelessWidget {
  const _TransferProgressRow({required this.progress, required this.wording});

  final TransferProgress progress;
  final _TransferWording wording;

  String get _doneText {
    final participle = wording.participle;
    return pluralize(
      progress.doneCount,
      'musique $participle',
      'musiques ${participle}s',
    );
  }

  String get _remainingText {
    return pluralize(progress.remainingCount, 'restante', 'restantes');
  }

  String get _failedText {
    final participle = wording.participle;
    return pluralize(
      progress.failedCount,
      'n\'a pas pu être $participle',
      'n\'ont pas pu être ${participle}s',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: _progressPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          if (progress.totalCount == 0)
            Text('Aucune musique à ${wording.verb}', style: mutedStyle)
          else
            ..._buildCounts(theme),
          if (progress.failedCount > 0)
            Text(
              _failedText,
              style: mutedStyle?.copyWith(color: theme.colorScheme.error),
            ),
          if (!progress.isEnabled)
            Text('${wording.noun} désactivé', style: mutedStyle),
        ],
      ),
    );
  }

  List<Widget> _buildCounts(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return [
      /* Side by side, or one above the other when the texts of the system are large */
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        children: [
          Text(_doneText, style: theme.textTheme.bodyMedium),
          Text(
            _remainingText,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      ExcludeSemantics(
        child: LinearProgressIndicator(
          value: progress.doneCount / progress.totalCount,
          color: progress.isEnabled ? null : colorScheme.outline,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ];
  }
}
