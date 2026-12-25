import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/models/scan/scanned_track_file.dart';
import 'package:anthos_app/data/repositories/library/library_editor.dart';
import 'package:anthos_app/data/repositories/library/library_store.dart';
import 'package:anthos_app/utils/clock.dart';

/// The music files of this device: the ones the scans find, and the ones downloaded from the server.
class LocalFilesRepository {
  const LocalFilesRepository({required this.store});

  final LibraryStore store;

  /// The files found by the scans, by path. The downloaded files are not part of them.
  Map<String, LocalFileRecord> readScannedFiles() {
    return {
      for (final file in store.state.localFilesByPath.values)
        if (!file.isDownloaded) file.path: file,
    };
  }

  List<LocalFileRecord> readDownloadedFiles() {
    return [
      for (final file in store.state.localFilesByPath.values)
        if (file.isDownloaded) file,
    ];
  }

  /// Adds the files of a scan to the library. A file whose music the library already knows, from
  /// another folder or another device, joins its track instead of making a new one.
  void addScannedFiles(List<ScannedTrackFile> files) {
    final addedAt = currentTime();

    store.edit((editor) {
      final replacedFingerprints = <String>{};

      for (final file in files) {
        final previousFile = editor.localFilesByPath[file.path];
        if (previousFile != null &&
            previousFile.fingerprint != file.fingerprint) {
          replacedFingerprints.add(previousFile.fingerprint);
        }

        _addScannedFile(editor, file, addedAt);
      }

      /* A file replaced by another music at the same path leaves its former track */
      _linkTracksToRemainingFiles(editor, replacedFingerprints);
    });
  }

  /// Removes files that are not on the device anymore. Their tracks stay in the library, for
  /// their frequency and their plays, and for the other devices.
  void removeFiles(Iterable<String> paths) {
    store.edit((editor) {
      final fingerprints = <String>{};

      for (final path in paths) {
        final file = editor.localFilesByPath[path];
        if (file == null) continue;

        fingerprints.add(file.fingerprint);
        editor.removeLocalFile(path);
      }

      _linkTracksToRemainingFiles(editor, fingerprints);
    });
  }

  /// Adds a file Anthos downloaded from the server: its track can now be played without network.
  void addDownloadedFile(LocalFileRecord file) {
    store.edit((editor) {
      editor.putLocalFile(file);

      final track = editor.track(file.fingerprint);
      if (track == null || track.localPath != null) return;

      editor.putTrack(track.copyWith(localPath: file.path));
    });
  }

  void _addScannedFile(
    LibraryEditor editor,
    ScannedTrackFile file,
    DateTime addedAt,
  ) {
    editor.putLocalFile(
      LocalFileRecord(
        path: file.path,
        fingerprint: file.fingerprint,
        size: file.size,
        modifiedAtMilliseconds: file.modifiedAtMilliseconds,
        isDownloaded: false,
      ),
    );

    final knownTrack = editor.track(file.fingerprint);
    editor.putTrack(
      knownTrack == null
          ? file.toNewTrack(addedAt)
          : file.updateTrack(knownTrack),
    );
  }

  /// Gives each track of [fingerprints] another file of the device with the same music, or none.
  void _linkTracksToRemainingFiles(
    LibraryEditor editor,
    Set<String> fingerprints,
  ) {
    final remainingPathByFingerprint = <String, String>{};
    for (final file in editor.localFilesByPath.values) {
      if (!fingerprints.contains(file.fingerprint)) continue;

      remainingPathByFingerprint.putIfAbsent(file.fingerprint, () => file.path);
    }

    for (final fingerprint in fingerprints) {
      final track = editor.track(fingerprint);
      if (track == null) continue;

      editor.putTrack(
        track.copyWith(localPath: remainingPathByFingerprint[fingerprint]),
      );
    }
  }
}
