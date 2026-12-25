import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/ui/core/view_models/playback_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const List<int> _durationsInMinutes = [15, 30, 45, 60, 90];

/// Chooses when the playback pauses by itself.
Future<void> showSleepTimerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (_) => const _SleepTimerSheet(),
  );
}

class _SleepTimerSheet extends ConsumerWidget {
  const _SleepTimerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(playbackControllerProvider);
    final sleepTimer = ref.watch(sleepTimerStateProvider);
    void close() => Navigator.of(context).pop();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              'Minuterie de sommeil',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          for (final minutes in _durationsInMinutes)
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: Text('Dans $minutes minutes'),
              onTap: () {
                controller.startSleepTimer(Duration(minutes: minutes));
                close();
              },
            ),
          ListTile(
            leading: const Icon(Icons.music_off_outlined),
            title: const Text('À la fin du titre'),
            onTap: () {
              controller.stopAtEndOfTrack();
              close();
            },
          ),
          if (sleepTimer.isActive)
            ListTile(
              leading: const Icon(Icons.timer_off_outlined),
              title: const Text('Désactiver la minuterie'),
              onTap: () {
                controller.cancelSleepTimer();
                close();
              },
            ),
        ],
      ),
    );
  }
}
