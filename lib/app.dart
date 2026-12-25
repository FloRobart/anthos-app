import 'dart:async';

import 'package:anthos_app/config/app_config.dart';
import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/data/services/sync/library_refresher.dart';
import 'package:anthos_app/routing/router.dart';
import 'package:anthos_app/ui/core/themes/app_theme.dart';
import 'package:anthos_app/ui/core/ui/utils/show_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root of the application.
class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  static const Locale _locale = Locale('fr', 'FR');

  late final AppLifecycleListener _lifecycleListener;
  late final StreamSubscription<String> _playbackErrorsSubscription;

  @override
  void initState() {
    super.initState();

    /* Back on the application after a while, the library looks for the changes of the other
       devices and of the music folders */
    final refresher = ref.read(libraryRefresherProvider);
    _lifecycleListener = AppLifecycleListener(
      onHide: refresher.onLeft,
      onShow: refresher.onResumed,
    );

    _playbackErrorsSubscription = ref
        .read(playbackControllerProvider)
        .errors
        .listen(showGlobalMessage);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    unawaited(_playbackErrorsSubscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConfig.appName,

      /* Localization */
      locale: _locale,
      supportedLocales: const [_locale],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      /* Theming: the charter of Anthos is dark */
      theme: AppTheme.build(),

      /* Routing */
      routerConfig: ref.watch(routerProvider),
      scaffoldMessengerKey: rootScaffoldMessengerKey,

      debugShowCheckedModeBanner: false,
    );
  }
}
