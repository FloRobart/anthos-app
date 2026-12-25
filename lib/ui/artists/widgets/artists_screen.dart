import 'package:anthos_app/domain/models/library/artist.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/ui/widgets/artist_avatar.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The artists of the library.
class ArtistsScreen extends ConsumerWidget {
  const ArtistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artists = ref.watch(
      playableLibraryProvider.select((library) => library.artists),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Artistes')),
      body: artists.isEmpty
          ? const EmptyState(
              icon: Icons.person_outline_rounded,
              title: 'Aucun artiste',
              message: 'Les artistes de vos musiques apparaîtront ici.',
            )
          : ListView.builder(
              itemExtent: 72,
              itemCount: artists.length,
              itemBuilder: (_, index) => _ArtistTile(artist: artists[index]),
            ),
    );
  }
}

class _ArtistTile extends StatelessWidget {
  const _ArtistTile({required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    final trackCount = pluralize(artist.tracks.length, 'titre', 'titres');
    final albumCount = pluralize(artist.albumCount, 'album', 'albums');

    return ListTile(
      leading: ArtistAvatar(name: artist.name, dimension: 48),
      title: Text(
        artist.name ?? unknownArtistName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        artist.albumCount == 0 ? trackCount : '$trackCount · $albumCount',
      ),
      onTap: () => context.push(AppRoutes.artistDetailsOf(artist.key)),
    );
  }
}
