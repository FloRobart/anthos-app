import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/themes/anthos_colors.dart';
import 'package:anthos_app/ui/core/ui/tracks/track_selection_bar.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_selection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A page showing a list of tracks, several of which can be selected: a long press on a track
/// starts the selection, then a tap on others adds them.
///
/// During the selection, the bar at the top counts the tracks, and the one at the bottom acts on
/// all of them. The "back" of the system ends the selection instead of leaving the page.
class TrackSelectionScaffold extends ConsumerStatefulWidget {
  const TrackSelectionScaffold({
    super.key,
    required this.appBar,
    required this.shownTracks,
    required this.bodyBuilder,
    this.playlistId,
  });

  /// The bar of the page, out of the selection.
  final AppBar appBar;

  /// The tracks of the list, in their order: the ones "Tout sélectionner" selects.
  final List<Track> shownTracks;

  /// Builds the page, whose tiles need the selection.
  final Widget Function(TrackSelection selection) bodyBuilder;

  /// The playlist the tracks are shown in, which offers to remove them.
  final String? playlistId;

  @override
  ConsumerState<TrackSelectionScaffold> createState() =>
      _TrackSelectionScaffoldState();
}

class _TrackSelectionScaffoldState
    extends ConsumerState<TrackSelectionScaffold> {
  /* Dart keeps the order in which a set is filled: the tracks join a playlist as they were chosen */
  Set<String> _selectedFingerprints = const {};

  void _toggle(Track track) {
    final fingerprints = {..._selectedFingerprints};
    final wasSelected = fingerprints.remove(track.fingerprint);
    if (!wasSelected) fingerprints.add(track.fingerprint);

    setState(() => _selectedFingerprints = fingerprints);
  }

  void _selectAll() {
    setState(() {
      _selectedFingerprints = {
        ..._selectedFingerprints,
        for (final track in widget.shownTracks) track.fingerprint,
      };
    });
  }

  void _clear() => setState(() => _selectedFingerprints = const {});

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(playableLibraryProvider);

    /* Read again at each change of the library: a frequency changes, a track may disappear */
    final selection = TrackSelection(
      tracks: [
        for (final fingerprint in _selectedFingerprints)
          ?library.playableTrack(fingerprint),
      ],
      onToggle: _toggle,
    );

    return PopScope(
      canPop: !selection.isActive,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _clear();
      },
      child: Scaffold(
        appBar: selection.isActive
            ? _buildSelectionAppBar(selection)
            : widget.appBar,
        body: widget.bodyBuilder(selection),
        bottomNavigationBar: selection.isActive
            ? TrackSelectionBar(
                tracks: selection.tracks,
                playlistId: widget.playlistId,
                onDone: _clear,
              )
            : null,
      ),
    );
  }

  AppBar _buildSelectionAppBar(TrackSelection selection) {
    final isEverythingSelected = widget.shownTracks.every(selection.contains);

    return AppBar(
      backgroundColor: AnthosColors.surfaceHigh,
      leading: IconButton(
        onPressed: _clear,
        tooltip: 'Annuler la sélection',
        icon: const Icon(Icons.close_rounded),
      ),
      title: Text(
        pluralize(selection.tracks.length, 'sélectionné', 'sélectionnés'),
      ),
      actions: [
        IconButton(
          onPressed: isEverythingSelected ? null : _selectAll,
          tooltip: 'Tout sélectionner',
          icon: const Icon(Icons.select_all_rounded),
        ),
      ],
    );
  }
}
