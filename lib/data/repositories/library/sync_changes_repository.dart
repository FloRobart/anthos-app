import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/models/sync/local_changes.dart';
import 'package:anthos_app/data/models/sync/server_rows.dart';
import 'package:anthos_app/data/repositories/library/library_editor.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/data/repositories/library/server_changes_merge.dart';
import 'package:anthos_app/domain/models/playlists/playlist.dart';
import 'package:anthos_app/domain/models/playlists/playlist_entry.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/utils/clock.dart';

/// The changes of the library exchanged with the server: the ones of this device to send, and the
/// ones of the other devices received.
class SyncChangesRepository {
  const SyncChangesRepository({required this.store});

  final LibraryStore store;

  /// The last version of the server this device received.
  int get syncCursor => store.state.syncCursor;

  /// The next changes of this device to send, at most what one request of the API accepts.
  LocalChanges readLocalChanges() {
    final state = store.state;

    final tracks = state.tracks.values
        .where((track) => track.hasLocalChanges)
        .take(Constantes.maximumPushedTracks)
        .toList();
    final playlists = state.playlists.values
        .where((playlist) => playlist.hasLocalChanges)
        .take(Constantes.maximumPushedPlaylists)
        .toList();

    return LocalChanges(
      tracks: tracks,
      playlists: playlists,
      playlistEntries: _readSendableEntries(state, playlists),
    );
  }

  /// Marks the changes the server received. A row changed again since it was read stays to send.
  void markChangesSent(LocalChanges changes) {
    store.edit((editor) {
      for (final sentTrack in changes.tracks) {
        _markTrackSent(editor, sentTrack);
      }
      for (final sentPlaylist in changes.playlists) {
        _markPlaylistSent(editor, sentPlaylist);
      }
      for (final sentEntry in changes.playlistEntries) {
        _markEntrySent(editor, sentEntry);
      }
    });
  }

  /// Writes a page of changes of the server in the library.
  void applyServerChanges(ServerChangesPage page) {
    final receivedAt = currentTime();

    store.edit((editor) {
      for (final serverTrack in page.tracks) {
        final localTrack = editor.track(serverTrack.fingerprint);
        editor.putTrack(
          mergeServerTrack(localTrack, serverTrack, receivedAt: receivedAt),
        );
      }
      for (final serverPlaylist in page.playlists) {
        final localPlaylist = editor.playlist(serverPlaylist.id);
        editor.putPlaylist(mergeServerPlaylist(localPlaylist, serverPlaylist));
      }
      for (final serverEntry in page.playlistEntries) {
        final localEntry = editor.entriesOf(
          serverEntry.playlistId,
        )[serverEntry.trackFingerprint];
        editor.putEntry(mergeServerPlaylistEntry(localEntry, serverEntry));
      }

      editor.syncCursor = page.cursor;
    });
  }

  /// Writes the track the server gave back after receiving its file.
  void applyUploadedTrack(ServerTrack serverTrack) {
    store.edit((editor) {
      final localTrack = editor.track(serverTrack.fingerprint);
      editor.putTrack(
        mergeServerTrack(localTrack, serverTrack, receivedAt: currentTime()),
      );
    });
  }

  /// Detaches the library from the account, after a logout: the tracks only the server had and
  /// the downloaded files leave the library; the rest stays, to send again to the next account.
  /// Returns the paths of the downloaded files, to delete from the device.
  List<String> detachFromAccount() {
    return store.edit((editor) {
      final downloadedPaths = [
        for (final file in editor.localFilesByPath.values)
          if (file.isDownloaded) file.path,
      ];
      downloadedPaths.forEach(editor.removeLocalFile);

      _detachTracks(editor);
      _detachPlaylists(editor);
      editor.syncCursor = 0;

      return downloadedPaths;
    });
  }

  /// The tracks of playlists that can be sent with [sentPlaylists]: the server ignores a track of a
  /// playlist it does not know yet, so the ones of a playlist still to send wait for it.
  List<PlaylistEntry> _readSendableEntries(
    LibraryState state,
    List<Playlist> sentPlaylists,
  ) {
    final sentPlaylistIds = {for (final playlist in sentPlaylists) playlist.id};

    return state.entriesByPlaylistId.values
        .expand((entries) => entries.values)
        .where((entry) => entry.hasLocalChanges)
        .where((entry) => _isPlaylistSent(state, entry, sentPlaylistIds))
        .take(Constantes.maximumPushedPlaylistEntries)
        .toList();
  }

  /// Whether the server knows the playlist of [entry], or receives it with the entry.
  bool _isPlaylistSent(
    LibraryState state,
    PlaylistEntry entry,
    Set<String> sentPlaylistIds,
  ) {
    final playlist = state.playlists[entry.playlistId];
    final isPlaylistOnServer = playlist != null && !playlist.hasLocalChanges;

    return isPlaylistOnServer || sentPlaylistIds.contains(entry.playlistId);
  }

  void _markTrackSent(LibraryEditor editor, Track sentTrack) {
    final track = editor.track(sentTrack.fingerprint);
    if (track == null) return;

    final isUnchanged = track.localRevision == sentTrack.localRevision;
    editor.putTrack(
      track.copyWith(
        syncedPlayCount: track.syncedPlayCount + sentTrack.pendingPlayCount,
        pendingPlayCount: track.pendingPlayCount - sentTrack.pendingPlayCount,
        isKnownByServer: true,
        localRevision: isUnchanged ? 0 : track.localRevision,
      ),
    );
  }

  void _markPlaylistSent(LibraryEditor editor, Playlist sentPlaylist) {
    final playlist = editor.playlist(sentPlaylist.id);
    if (playlist == null ||
        playlist.localRevision != sentPlaylist.localRevision) {
      return;
    }

    editor.putPlaylist(playlist.copyWith(localRevision: 0));
  }

  void _markEntrySent(LibraryEditor editor, PlaylistEntry sentEntry) {
    final entry = editor.entriesOf(
      sentEntry.playlistId,
    )[sentEntry.trackFingerprint];
    if (entry == null || entry.localRevision != sentEntry.localRevision) return;

    editor.putEntry(entry.copyWith(localRevision: 0));
  }

  /// Keeps the tracks whose file is on the device, as tracks the server does not know.
  void _detachTracks(LibraryEditor editor) {
    final localPathByFingerprint = <String, String>{};
    for (final file in editor.localFilesByPath.values) {
      localPathByFingerprint.putIfAbsent(file.fingerprint, () => file.path);
    }

    for (final track in editor.tracks.values.toList()) {
      final localPath = localPathByFingerprint[track.fingerprint];
      if (localPath == null) {
        editor.removeTrack(track.fingerprint);
        continue;
      }

      editor.putTrack(
        track.copyWith(
          localPath: localPath,
          syncedPlayCount: track.playCount,
          pendingPlayCount: 0,
          isUploaded: false,
          hasServerCover: false,
          isKnownByServer: false,
          localRevision: track.localRevision + 1,
        ),
      );
    }
  }

  /// Keeps the playlists, as playlists the server does not know.
  void _detachPlaylists(LibraryEditor editor) {
    for (final playlist in editor.playlists.values.toList()) {
      editor.putPlaylist(
        playlist.copyWith(localRevision: playlist.localRevision + 1),
      );
    }

    for (final entries in editor.entriesByPlaylistId.values.toList()) {
      for (final entry in entries.values.toList()) {
        editor.putEntry(entry.copyWith(localRevision: entry.localRevision + 1));
      }
    }
  }
}
