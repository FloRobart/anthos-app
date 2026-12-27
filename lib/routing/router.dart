import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/routing/route_guard.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/albums/widgets/album_details_screen.dart';
import 'package:anthos_app/ui/albums/widgets/albums_screen.dart';
import 'package:anthos_app/ui/artists/widgets/artist_details_screen.dart';
import 'package:anthos_app/ui/artists/widgets/artists_screen.dart';
import 'package:anthos_app/ui/auth/code_entry/widgets/code_entry_screen.dart';
import 'package:anthos_app/ui/auth/login/widgets/login_screen.dart';
import 'package:anthos_app/ui/library/widgets/library_screen.dart';
import 'package:anthos_app/ui/player/widgets/now_playing_screen.dart';
import 'package:anthos_app/ui/playlists/widgets/playlist_details_screen.dart';
import 'package:anthos_app/ui/playlists/widgets/playlists_screen.dart';
import 'package:anthos_app/ui/queue/widgets/queue_screen.dart';
import 'package:anthos_app/ui/settings/widgets/equalizer_screen.dart';
import 'package:anthos_app/ui/settings/widgets/failed_transfers_screen.dart';
import 'package:anthos_app/ui/settings/widgets/hidden_tracks_screen.dart';
import 'package:anthos_app/ui/settings/widgets/settings_screen.dart';
import 'package:anthos_app/ui/shell/app_shell.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Provides the [GoRouter] of the application, which redirects according to the session.
/// A single router for the whole life of the application: it is told about the changes, instead
/// of being created again, which would lose the current page.
final routerProvider = Provider<GoRouter>((ref) {
  final stateChangeNotifier = ValueNotifier<int>(0);
  ref.listen(authNotifierProvider, (_, _) => stateChangeNotifier.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.library,
    refreshListenable: stateChangeNotifier,
    /* Debug builds only: a release would log every page visited in the console */
    debugLogDiagnostics: kDebugMode,
    onException: (_, _, router) => router.go(AppRoutes.library),
    redirect: (_, state) => resolveRedirect(
      authStatus: ref.read(authNotifierProvider),
      location: state.matchedLocation,
      isLoginRequired: kIsWeb,
    ),
    routes: [
      _buildMainRoute(),
      GoRoute(
        path: AppRoutes.player,
        pageBuilder: (_, state) =>
            _buildSlideUpPage(state, const NowPlayingScreen()),
      ),
      GoRoute(path: AppRoutes.queue, builder: (_, _) => const QueueScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.codeEntry,
        builder: (_, _) => const CodeEntryScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    stateChangeNotifier.dispose();
  });

  return router;
});

/// The four tabs, which keep their pages when the user goes from one to another. The paths of
/// the pages inside a tab are relative to it: the full ones are in [AppRoutes].
StatefulShellRoute _buildMainRoute() {
  return StatefulShellRoute.indexedStack(
    builder: (_, _, navigationShell) =>
        AppShell(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.library,
            builder: (_, _) => const LibraryScreen(),
            routes: [
              GoRoute(
                path: 'settings',
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'equalizer',
                    builder: (_, _) => const EqualizerScreen(),
                  ),
                  GoRoute(
                    path: 'hidden',
                    builder: (_, _) => const HiddenTracksScreen(),
                  ),
                  GoRoute(
                    path: 'failed_transfers',
                    builder: (_, _) => const FailedTransfersScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.albums,
            builder: (_, _) => const AlbumsScreen(),
            routes: [
              GoRoute(
                path: ':key',
                builder: (_, state) =>
                    AlbumDetailsScreen(albumKey: _readKey(state)),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.artists,
            builder: (_, _) => const ArtistsScreen(),
            routes: [
              GoRoute(
                path: ':key',
                builder: (_, state) =>
                    ArtistDetailsScreen(artistKey: _readKey(state)),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.playlists,
            builder: (_, _) => const PlaylistsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => PlaylistDetailsScreen(
                  playlistId: state.pathParameters['id'] ?? '',
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// The key of an album or of an artist, written in the address by [encodeRouteKey].
String? _readKey(GoRouterState state) =>
    decodeRouteKey(state.pathParameters['key']);

/// The player comes from the bottom, where the mini player is.
CustomTransitionPage<void> _buildSlideUpPage(
  GoRouterState state,
  Widget child,
) {
  final slide = Tween(
    begin: const Offset(0, 1),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (_, animation, _, child) {
      return SlideTransition(position: animation.drive(slide), child: child);
    },
  );
}
