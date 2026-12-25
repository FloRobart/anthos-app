import 'package:anthos_app/domain/models/library/album.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/ui/widgets/cover_image.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The albums of the library, as a grid of covers.
class AlbumsScreen extends ConsumerWidget {
  const AlbumsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(
      playableLibraryProvider.select((library) => library.albums),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Albums')),
      body: albums.isEmpty
          ? const EmptyState(
              icon: Icons.album_outlined,
              title: 'Aucun album',
              message: 'Les albums de vos musiques apparaîtront ici.',
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.76,
              ),
              itemCount: albums.length,
              itemBuilder: (_, index) => _AlbumCard(album: albums[index]),
            ),
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push(AppRoutes.albumDetailsOf(album.key)),
      child: LayoutBuilder(
        builder: (_, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoverImage(
              track: album.coverTrack,
              dimension: constraints.maxWidth,
              borderRadius: 12,
            ),
            const SizedBox(height: 8),
            Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              album.artist ?? unknownArtistName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
