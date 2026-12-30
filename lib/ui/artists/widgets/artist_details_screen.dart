import 'package:anthos_app/domain/models/library/artist.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_actions_sheet.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_selection_scaffold.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_tile.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/ui/widgets/artist_avatar.dart';
import 'package:anthos_app/ui/core/ui/widgets/collection_header.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:anthos_app/ui/core/view_models/track_selection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// An artist: its tracks, album by album.
class ArtistDetailsScreen extends ConsumerWidget {
  const ArtistDetailsScreen({super.key, required this.artistKey});

  final String? artistKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artistKey = this.artistKey;
    final artist = artistKey == null
        ? null
        : ref.watch(
            playableLibraryProvider.select(
              (library) => library.artist(artistKey),
            ),
          );

    if (artist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_outline_rounded,
          title: 'Artiste introuvable',
          message: 'Ses titres ont peut-être été masqués, ou ne sont plus sur cet appareil.',
        ),
      );
    }

    return TrackSelectionScaffold(
      appBar: AppBar(),
      shownTracks: artist.tracks,
      bodyBuilder: (selection) =>
          _ArtistContent(artist: artist, selection: selection),
    );
  }
}

class _ArtistContent extends ConsumerWidget {
  const _ArtistContent({required this.artist, required this.selection});

  final Artist artist;
  final TrackSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = PlaybackSource.artist(artist.key);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: CollectionHeader(
            picture: ArtistAvatar(name: artist.name, dimension: 140),
            title: artist.name ?? unknownArtistName,
            subtitle: artist.albumCount == 0
                ? null
                : pluralize(artist.albumCount, 'album', 'albums'),
            tracks: artist.tracks,
            source: source,
          ),
        ),
        SliverFixedExtentList.builder(
          itemExtent: trackTileHeight,
          itemCount: artist.tracks.length,
          itemBuilder: (_, index) {
            final track = artist.tracks[index];

            return TrackTile(
              track: track,
              selection: selection,
              subtitle: track.displayAlbum,
              onTap: () => ref.read(trackActionsProvider).play(track, source),
              onMoreTap: () => showTrackActions(context, ref, track),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
