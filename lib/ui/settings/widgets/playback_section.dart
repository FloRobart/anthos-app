import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/player/widgets/sleep_timer_sheet.dart';
import 'package:anthos_app/ui/settings/view_models/settings_viewmodel.dart';
import 'package:anthos_app/ui/settings/widgets/settings_section.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The crossfade, the equalizer and the sleep timer.
class PlaybackSection extends ConsumerWidget {
  const PlaybackSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasEqualizer =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    return SettingsSection(
      title: 'Lecture',
      children: [
        const _CrossfadeTile(),
        if (hasEqualizer)
          ListTile(
            leading: const Icon(Icons.equalizer_rounded),
            title: const Text('Égaliseur'),
            onTap: () => context.push(AppRoutes.equalizer),
          ),
        ListTile(
          leading: const Icon(Icons.bedtime_outlined),
          title: const Text('Minuterie de sommeil'),
          onTap: () => showSleepTimerSheet(context),
        ),
      ],
    );
  }
}

/// The time during which a track fades out while the next one fades in.
class _CrossfadeTile extends ConsumerStatefulWidget {
  const _CrossfadeTile();

  @override
  ConsumerState<_CrossfadeTile> createState() => _CrossfadeTileState();
}

class _CrossfadeTileState extends ConsumerState<_CrossfadeTile> {
  /// The value under the finger: the settings are written once the finger is lifted.
  double? _draggedSeconds;

  @override
  Widget build(BuildContext context) {
    final crossfade = ref.watch(
      appSettingsProvider.select((settings) => settings.crossfade),
    );
    final seconds = _draggedSeconds ?? crossfade.inSeconds.toDouble();
    final maximumSeconds = Constantes.maximumCrossfade.inSeconds.toDouble();

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.blur_linear_rounded),
          title: const Text('Fondu enchaîné'),
          subtitle: Text(
            seconds == 0 ? 'Désactivé' : '${seconds.round()} secondes',
          ),
        ),
        Slider(
          value: seconds,
          max: maximumSeconds,
          divisions: maximumSeconds.round(),
          label: '${seconds.round()} s',
          onChanged: (value) => setState(() => _draggedSeconds = value),
          onChangeEnd: (value) async {
            await ref
                .read(settingsViewModelProvider)
                .setCrossfade(Duration(seconds: value.round()));
            if (mounted) setState(() => _draggedSeconds = null);
          },
        ),
      ],
    );
  }
}
