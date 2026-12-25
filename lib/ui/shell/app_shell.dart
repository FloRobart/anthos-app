import 'package:anthos_app/ui/player/widgets/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/* Width from which the navigation goes to the side of the screen */
const double _wideScreenWidth = 840;

/// A main page of the navigation.
class _Destination {
  const _Destination(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

const List<_Destination> _destinations = [
  _Destination(Icons.music_note_outlined, Icons.music_note_rounded, 'Musiques'),
  _Destination(Icons.album_outlined, Icons.album_rounded, 'Albums'),
  _Destination(Icons.person_outline_rounded, Icons.person_rounded, 'Artistes'),
  _Destination(
    Icons.queue_music_outlined,
    Icons.queue_music_rounded,
    'Playlists',
  ),
];

/// The frame of the main pages: the navigation, and the current track above it.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Opens a main page. A tap on the page already open goes back to its start.
  void _goToBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.sizeOf(context).width >= _wideScreenWidth;
    if (isWideScreen) return _buildWideLayout();

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _goToBranch,
            destinations: [
              for (final destination in _destinations)
                NavigationDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.selectedIcon),
                  label: destination.label,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWideLayout() {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _goToBranch,
            labelType: NavigationRailLabelType.all,
            destinations: [
              for (final destination in _destinations)
                NavigationRailDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.selectedIcon),
                  label: Text(destination.label),
                ),
            ],
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(child: navigationShell),
                const MiniPlayer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
