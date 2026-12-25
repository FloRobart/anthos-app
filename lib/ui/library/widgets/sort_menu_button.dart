import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/domain/models/tracks/track_sort.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Chooses the order of the list of the tracks. The playback in order follows it too.
class SortMenuButton extends ConsumerWidget {
  const SortMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSort = ref.watch(
      appSettingsProvider.select((settings) => settings.trackSort),
    );

    return PopupMenuButton<TrackSort>(
      tooltip: 'Trier',
      icon: const Icon(Icons.sort_rounded),
      initialValue: currentSort,
      onSelected: (sort) {
        ref
            .read(settingsRepositoryProvider)
            .update((settings) => settings.copyWith(trackSort: sort));
      },
      itemBuilder: (_) => [
        for (final sort in TrackSort.values)
          CheckedPopupMenuItem(
            value: sort,
            checked: sort == currentSort,
            child: Text(sort.label),
          ),
      ],
    );
  }
}
