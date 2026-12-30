import 'package:anthos_app/data/repositories/covers/cover_repository.dart';
import 'package:anthos_app/domain/models/library/album.dart';
import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/tracks/track_display.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_actions_sheet.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_selection_scaffold.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_tile.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/ui/widgets/collection_header.dart';
import 'package:anthos_app/ui/core/ui/widgets/cover_image.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:anthos_app/ui/core/view_models/track_selection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// An album: its cover, then its tracks in their order.
class AlbumDetailsScreen extends ConsumerWidget {
  const AlbumDetailsScreen({super.key, required this.albumKey});

  final String? albumKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumKey = this.albumKey;
    final album = albumKey == null
        ? null
        : ref.watch(
            playableLibraryProvider.select(
              (library) => library.album(albumKey),
            ),
          );

    if (album == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.album_outlined,
          title: 'Album introuvable',
          message: 'Ses titres ont peut-être été masqués, ou ne sont plus sur cet appareil.',
        ),
      );
    }

    return TrackSelectionScaffold(
      appBar: AppBar(),
      shownTracks: album.tracks,
      bodyBuilder: (selection) =>
          _AlbumContent(album: album, selection: selection),
    );
  }
}

class _AlbumContent extends ConsumerWidget {
  const _AlbumContent({required this.album, required this.selection});

  final Album album;
  final TrackSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = PlaybackSource.album(album.key);
    final releaseYear = album.releaseYear;
    final artist = album.artist ?? unknownArtistName;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: CollectionHeader(
            picture: CoverImage(
              track: album.coverTrack,
              dimension: 220,
              size: CoverSize.large,
              borderRadius: 16,
            ),
            title: album.title,
            subtitle: releaseYear == null ? artist : '$artist · $releaseYear',
            tracks: album.tracks,
            source: source,
          ),
        ),
        SliverFixedExtentList.builder(
          itemExtent: trackTileHeight,
          itemCount: album.tracks.length,
          itemBuilder: (_, index) {
            final track = album.tracks[index];

            return TrackTile(
              track: track,
              selection: selection,
              trackNumber: track.trackNumber ?? index + 1,
              subtitle: formatTrackDuration(track.duration),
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
