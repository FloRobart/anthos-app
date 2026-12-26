import 'package:anthos_app/data/repositories/library/playable_library_reader.dart';
import 'package:anthos_app/data/repositories/settings/settings_repository.dart';
import 'package:anthos_app/data/services/scan/library_scan_service.dart';
import 'package:anthos_app/data/services/scan/scan_progress.dart';
import 'package:anthos_app/data/services/sync/sync_service.dart';
import 'package:anthos_app/data/services/sync/transfer_service.dart';
import 'package:anthos_app/domain/models/library/playable_library.dart';
import 'package:anthos_app/domain/models/settings/app_settings.dart';
import 'package:anthos_app/domain/models/sync/sync_status.dart';
import 'package:anthos_app/domain/models/sync/transfer_status.dart';
import 'package:anthos_app/ui/core/view_models/followed_value.dart';

/// The library the screens show: the tracks that can be played here.
final playableLibraryProvider = followedValueProvider<PlayableLibrary>(
  current: (ref) => ref.watch(playableLibraryReaderProvider).current,
  changes: (ref) => ref.watch(playableLibraryReaderProvider).changes,
);

final appSettingsProvider = followedValueProvider<AppSettings>(
  current: (ref) => ref.watch(settingsRepositoryProvider).settings,
  changes: (ref) => ref.watch(settingsRepositoryProvider).changes,
);

/// Where the scan of the device stands, null when none runs.
final scanProgressProvider = followedValueProvider<ScanProgress?>(
  current: (ref) => null,
  changes: (ref) => ref.watch(libraryScanServiceProvider).progress,
);

final syncStatusProvider = followedValueProvider<SyncStatus>(
  current: (ref) => ref.watch(syncServiceProvider).status,
  changes: (ref) => ref.watch(syncServiceProvider).statusChanges,
);

final transferStatusProvider = followedValueProvider<TransferStatus>(
  current: (ref) => ref.watch(transferServiceProvider).status,
  changes: (ref) => ref.watch(transferServiceProvider).statusChanges,
);
