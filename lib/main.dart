import 'dart:async';

import 'package:anthos_app/app.dart';
import 'package:anthos_app/config/app_config.dart';
import 'package:anthos_app/config/assets.dart';
import 'package:anthos_app/data/repositories/library/library_providers.dart';
import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/data/services/audio/audio_service_starter.dart';
import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:anthos_app/data/services/sync/library_refresher.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts Anthos. Only what the first screen needs is awaited: the library, the playback service
/// and the synchronisation start beside it, so that the application opens at once.
void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        debugPrint('FlutterError caught: ${details.exceptionAsString()}');
      };

      /* Linux plays with libmpv; Android, Windows and the web have their own player */
      JustAudioMediaKit.ensureInitialized(linux: true, windows: false);

      final (preferences, _) = await (
        SharedPreferences.getInstance(),
        AppConfig.load(),
      ).wait;
      await initializeDateFormatting(AppConfig.localization);
      Intl.defaultLocale = AppConfig.localization;

      _registerFontLicense();

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      _startBackgroundWork(container);

      runApp(
        UncontrolledProviderScope(container: container, child: const App()),
      );
    },
    (error, stack) {
      debugPrint('Uncaught zone error: $error');
      debugPrint(stack.toString());
    },
  );
}

/// Shows the licence of the Inter font with the ones of the packages. It is read only when the
/// page of the licences opens.
void _registerFontLicense() {
  LicenseRegistry.addLicense(() async* {
    final licenseText = await rootBundle.loadString(Assets.interLicense);
    yield LicenseEntryWithLineBreaks(const ['Inter'], licenseText);
  });
}

/// Loads the library, starts the playback service (notification, Android Auto, home widget) and
/// the synchronisation, without delaying the first screen.
void _startBackgroundWork(ProviderContainer container) {
  unawaited(container.read(libraryStoreProvider).load());
  unawaited(startAudioService(container.read(audioHandlerProvider)));
  unawaited(container.read(libraryRefresherProvider).start());
}
