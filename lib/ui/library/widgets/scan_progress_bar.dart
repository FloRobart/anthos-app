import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows that the device is being scanned, and how far, while new music is read.
class ScanProgressBar extends ConsumerWidget {
  const ScanProgressBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(scanProgressProvider);
    if (progress == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final hasNewFiles = progress.newFileCount > 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: hasNewFiles
                ? progress.readFileCount / progress.newFileCount
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            hasNewFiles
                ? 'Nouvelles musiques : ${progress.readFileCount} / ${progress.newFileCount}'
                : 'Recherche de nouvelles musiques…',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
