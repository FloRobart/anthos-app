import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/repositories/library/playable_library_reader.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/ui/utils/show_message.dart';
import 'package:anthos_app/ui/core/ui/widgets/text_input_dialog.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/core/view_models/track_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/* Returned by the sheet when the user wants a new playlist */
const String _newPlaylistChoice = '';

/// Asks in which playlist to add [tracks], a new one included, then adds them. Returns false when
/// the user gives up.
Future<bool> addToChosenPlaylist(
  BuildContext context,
  WidgetRef ref,
  List<Track> tracks,
) async {
  final choice = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => const _PlaylistPicker(),
  );
  if (choice == null || !context.mounted) return false;

  final playlist = choice == _newPlaylistChoice
      ? await _createPlaylist(context, ref)
      : ref.read(playableLibraryProvider).playlist(choice);
  if (playlist == null || !context.mounted) return false;

  ref.read(trackActionsProvider).addToPlaylist(playlist.id, tracks);
  final addedLabel = tracks.length > 1 ? 'Titres ajoutés' : 'Ajouté';
  showMessage(context, '$addedLabel à ${quote(playlist.name)}');
  return true;
}

Future<Playlist?> _createPlaylist(BuildContext context, WidgetRef ref) async {
  final playlistRepository = ref.read(playlistRepositoryProvider);
  final libraryReader = ref.read(playableLibraryReaderProvider);
  final name = await showTextInputDialog(
    context,
    title: 'Nouvelle playlist',
    label: 'Nom de la playlist',
    maximumLength: Constantes.maximumPlaylistNameLength,
    confirmLabel: 'Créer',
  );
  if (name == null) return null;

  final playlistId = playlistRepository.createPlaylist(name);
  return libraryReader.current.playlist(playlistId);
}

class _PlaylistPicker extends ConsumerWidget {
  const _PlaylistPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(
      playableLibraryProvider.select((library) => library.playlists),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Text(
            'Ajouter à une playlist',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.add_rounded),
          title: const Text('Nouvelle playlist'),
          onTap: () => Navigator.of(context).pop(_newPlaylistChoice),
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: playlists.length,
            itemBuilder: (_, index) {
              final playlist = playlists[index];

              return ListTile(
                leading: Icon(
                  playlist.isFavorites
                      ? Icons.favorite_rounded
                      : Icons.queue_music_rounded,
                ),
                title: Text(playlist.name),
                onTap: () => Navigator.of(context).pop(playlist.id),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
