import 'package:anthos_app/domain/models/playback/playback_source.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/ui/tracks/source_play_buttons.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_actions_sheet.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_selection_scaffold.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_tile.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:anthos_app/ui/core/view_models/track_selection.dart';
import 'package:anthos_app/ui/library/widgets/library_empty_state.dart';
import 'package:anthos_app/ui/library/widgets/permission_card.dart';
import 'package:anthos_app/ui/library/widgets/scan_progress_bar.dart';
import 'package:anthos_app/ui/library/widgets/sort_menu_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// All the music: the tracks of the device, and the ones of the server for a logged in user.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      _query = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(playableLibraryProvider);
    final sort = ref.watch(
      appSettingsProvider.select((settings) => settings.trackSort),
    );
    final tracks = library.searchTracks(_query, sort);

    return TrackSelectionScaffold(
      shownTracks: tracks,
      appBar: AppBar(
        title: _isSearching ? _buildSearchField() : const Text('Musiques'),
        actions: [
          IconButton(
            onPressed: _toggleSearch,
            tooltip: _isSearching ? 'Fermer la recherche' : 'Rechercher',
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
            ),
          ),
          const SortMenuButton(),
          IconButton(
            onPressed: () => context.push(AppRoutes.settings),
            tooltip: 'Réglages',
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      bodyBuilder: (selection) => Column(
        children: [
          const ScanProgressBar(),
          const PermissionCard(),
          if (!_isSearching && library.tracks.isNotEmpty)
            _LibraryHeader(trackCount: library.tracks.length),
          Expanded(child: _buildTrackList(library.isLoaded, tracks, selection)),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,

      /* Not when the field comes back after a selection: the keyboard would hide the results */
      autofocus: _query.isEmpty,
      textInputAction: TextInputAction.search,
      onChanged: (query) => setState(() => _query = query),
      decoration: const InputDecoration(
        hintText: 'Titre, artiste, album…',
        isDense: true,
        prefixIcon: Icon(Icons.search_rounded),
      ),
    );
  }

  Widget _buildTrackList(
    bool isLoaded,
    List<Track> tracks,
    TrackSelection selection,
  ) {
    if (!isLoaded) return const SizedBox.shrink();
    if (tracks.isEmpty) return LibraryEmptyState(isSearching: _isSearching);

    return ListView.builder(
      itemExtent: trackTileHeight,
      itemCount: tracks.length,
      itemBuilder: (_, index) {
        final track = tracks[index];

        return TrackTile(
          track: track,
          selection: selection,
          onTap: () => ref
              .read(trackActionsProvider)
              .play(track, const PlaybackSource.library()),
          onMoreTap: () => showTrackActions(context, ref, track),
        );
      },
    );
  }
}

class _LibraryHeader extends StatelessWidget {
  const _LibraryHeader({required this.trackCount});

  final int trackCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SourcePlayButtons(
            source: PlaybackSource.library(),
            isEnabled: true,
          ),
          const SizedBox(height: 8),
          Text(
            pluralize(trackCount, 'titre', 'titres'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
