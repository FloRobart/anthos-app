import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/models/library/local_file_record.dart';
import 'package:anthos_app/data/repositories/library/library_editor.dart';
import 'package:anthos_app/data/services/sync/transfer_inventory.dart';
import 'package:anthos_app/domain/models/sync/transfer_progress.dart';
import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_transfers.dart';
import '../../helpers/test_library.dart';

void main() {
  test('counts apart what is sent, downloaded and left', () {
    final inventory = _buildInventory([
      _buildTrack('sent', file: buildTestLocalFile('sent'), isUploaded: true),
      _buildTrack('to send', file: buildTestLocalFile('to send')),
      _buildTrack('to send too', file: buildTestLocalFile('to send too')),
      _buildTrack(
        'downloaded',
        file: buildTestLocalFile('downloaded', isDownloaded: true),
        isUploaded: true,
      ),
      _buildTrack('to download', isUploaded: true),
    ]);

    expect(
      inventory.countUploads(isEnabled: true),
      const TransferProgress(doneCount: 1, remainingCount: 2),
    );
    expect(
      inventory.countDownloads(isEnabled: true),
      const TransferProgress(doneCount: 1, remainingCount: 1),
    );
    expect(inventory.findNextUpload()?.fingerprint, 'to send');
    expect(inventory.findNextDownload()?.fingerprint, 'to download');
  });

  test('ignores the hidden tracks, and the files no one sent yet', () {
    final inventory = _buildInventory([
      _buildTrack('hidden', file: buildTestLocalFile('hidden'), isHidden: true),
      _buildTrack('hidden on the server', isUploaded: true, isHidden: true),
      _buildTrack('still on another device'),
    ]);

    expect(inventory.countUploads(isEnabled: true), const TransferProgress());
    expect(inventory.countDownloads(isEnabled: true), const TransferProgress());
    expect(inventory.findNextUpload(), isNull);
    expect(inventory.findNextDownload(), isNull);
  });

  test('counts apart the files that cannot be transferred', () {
    final inventory = _buildInventory(
      [
        _buildTrack('refused', file: buildTestLocalFile('refused')),
        _buildTrack(
          'too large',
          file: buildTestLocalFile('too large'),
          fileSize: Constantes.maximumUploadedFileSize + 1,
        ),
        _buildTrack('damaged', isUploaded: true),
      ],
      failedFingerprints: {'refused', 'damaged'},
    );

    expect(
      inventory.countUploads(isEnabled: true),
      const TransferProgress(failedCount: 2),
    );
    expect(
      inventory.countDownloads(isEnabled: true),
      const TransferProgress(failedCount: 1),
    );
    expect(inventory.findNextUpload(), isNull);
    expect(inventory.findNextDownload(), isNull);
  });

  test('counts a new file at once, but sends it once the server knows it', () {
    final inventory = _buildInventory([
      _buildTrack(
        'just found',
        file: buildTestLocalFile('just found'),
        isKnownByServer: false,
      ),
    ]);

    expect(
      inventory.countUploads(isEnabled: true),
      const TransferProgress(remainingCount: 1),
    );
    expect(inventory.findNextUpload(), isNull);
  });
}

/// A track with the file it has on the device, if any.
typedef _TrackWithFile = ({Track track, LocalFileRecord? file});

_TrackWithFile _buildTrack(
  String fingerprint, {
  LocalFileRecord? file,
  bool isUploaded = false,
  bool isHidden = false,
  bool isKnownByServer = true,
  int fileSize = 1000,
}) {
  final track = buildTestTrack(
    fingerprint,
    localPath: file?.path,
    isUploaded: isUploaded,
    isDeleted: isHidden,
  ).copyWith(isKnownByServer: isKnownByServer, fileSize: fileSize);

  return (track: track, file: file);
}

TransferInventory _buildInventory(
  List<_TrackWithFile> tracksWithFiles, {
  Set<String> failedFingerprints = const {},
}) {
  return TransferInventory(
    library: LibraryState(
      tracks: {
        for (final (:track, file: _) in tracksWithFiles)
          track.fingerprint: track,
      },
      localFilesByPath: {
        for (final (track: _, :file) in tracksWithFiles) ?file?.path: ?file,
      },
      playlists: const {},
      entriesByPlaylistId: const {},
      syncCursor: 0,
    ),
    failedFingerprints: failedFingerprints,
  );
}
