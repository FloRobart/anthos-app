import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/ui/core/ui/widgets/cover_image.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The tracks the user hid, which can be shown again.
class HiddenTracksScreen extends ConsumerWidget {
  const HiddenTracksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hiddenTracks = ref.watch(
      playableLibraryProvider.select((library) => library.hiddenTracks),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Titres masqués')),
      body: hiddenTracks.isEmpty
          ? const EmptyState(
              icon: Icons.visibility_outlined,
              title: 'Aucun titre masqué',
              message: 'Les titres que vous masquez depuis leur menu apparaissent ici.',
            )
          : ListView.builder(
              itemExtent: 72,
              itemCount: hiddenTracks.length,
              itemBuilder: (_, index) {
                final track = hiddenTracks[index];

                return ListTile(
                  leading: CoverImage(track: track, dimension: 46),
                  title: Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    track.displayArtist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      ref
                          .read(trackActionsProvider)
                          .setHidden(track, isHidden: false);
                    },
                    child: const Text('Afficher'),
                  ),
                );
              },
            ),
    );
  }
}
