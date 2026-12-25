import 'dart:async';

import 'package:anthos_app/data/services/audio/audio_providers.dart';
import 'package:anthos_app/ui/core/ui/widgets/empty_state.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/settings/view_models/settings_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/* Android gives the bands of its equalizer once a track is loaded: past this wait, there is none */
const Duration _parametersTimeout = Duration(seconds: 3);

/// The equalizer of Android: the gain of each band of frequencies.
class EqualizerScreen extends ConsumerStatefulWidget {
  const EqualizerScreen({super.key});

  @override
  ConsumerState<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends ConsumerState<EqualizerScreen> {
  late final Future<AndroidEqualizerParameters?> _parameters =
      _readParameters();

  /// The gains while the user moves a slider: the settings are written once the finger is lifted.
  List<double>? _draggedGains;

  Future<AndroidEqualizerParameters?> _readParameters() async {
    final equalizer = ref.read(playbackControllerProvider).equalizer;
    if (equalizer == null) return null;

    try {
      return await equalizer.parameters.timeout(_parametersTimeout);
    } on TimeoutException {
      return null;
    }
  }

  List<double> _readGains(int bandCount) {
    final savedGains = ref.read(appSettingsProvider).equalizerGains;
    final gains = _draggedGains ?? savedGains;

    return [
      for (var index = 0; index < bandCount; index++)
        index < gains.length ? gains[index] : 0,
    ];
  }

  void _changeGain(int bandCount, int bandIndex, double gain) {
    final gains = _readGains(bandCount)..[bandIndex] = gain;
    setState(() => _draggedGains = gains);
  }

  Future<void> _saveGains(List<double> gains) async {
    await ref.read(settingsViewModelProvider).setEqualizerGains(gains);
    if (mounted) setState(() => _draggedGains = null);
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = ref.watch(
      appSettingsProvider.select((settings) => settings.isEqualizerEnabled),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Égaliseur')),
      body: FutureBuilder<AndroidEqualizerParameters?>(
        future: _parameters,
        builder: (_, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final parameters = snapshot.data;
          if (parameters == null) {
            return const EmptyState(
              icon: Icons.equalizer_rounded,
              title: 'Égaliseur indisponible',
              message: 'Lancez une musique, puis revenez ici pour régler l\'égaliseur.',
            );
          }

          return _buildEqualizer(parameters, isEnabled);
        },
      ),
    );
  }

  Widget _buildEqualizer(
    AndroidEqualizerParameters parameters,
    bool isEnabled,
  ) {
    final bandCount = parameters.bands.length;
    final gains = _readGains(bandCount);
    final viewModel = ref.read(settingsViewModelProvider);

    return Column(
      children: [
        SwitchListTile(
          value: isEnabled,
          onChanged: viewModel.setEqualizerEnabled,
          title: const Text('Activer l\'égaliseur'),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var index = 0; index < bandCount; index++)
                _BandSlider(
                  frequency: parameters.bands[index].centerFrequency,
                  gain: gains[index],
                  minimumGain: parameters.minDecibels,
                  maximumGain: parameters.maxDecibels,
                  isEnabled: isEnabled,
                  onChanged: (gain) => _changeGain(bandCount, index, gain),
                  onChangeEnd: (_) => _saveGains(_readGains(bandCount)),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: isEnabled
                ? () => _saveGains(List.filled(bandCount, 0))
                : null,
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Remettre à zéro'),
          ),
        ),
      ],
    );
  }
}

class _BandSlider extends StatelessWidget {
  const _BandSlider({
    required this.frequency,
    required this.gain,
    required this.minimumGain,
    required this.maximumGain,
    required this.isEnabled,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final double frequency;
  final double gain;
  final double minimumGain;
  final double maximumGain;
  final bool isEnabled;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  String _formatFrequency() {
    if (frequency < 1000) return '${frequency.round()} Hz';

    return '${(frequency / 1000).toStringAsFixed(1).replaceAll('.', ',')} kHz';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roundedGain = gain.round();

    return Column(
      children: [
        Text(
          roundedGain > 0 ? '+$roundedGain dB' : '$roundedGain dB',
          style: theme.textTheme.bodySmall,
        ),
        Expanded(
          child: RotatedBox(
            quarterTurns: 3,
            child: Slider(
              value: gain.clamp(minimumGain, maximumGain),
              min: minimumGain,
              max: maximumGain,
              onChanged: isEnabled ? onChanged : null,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ),
        Text(_formatFrequency(), style: theme.textTheme.bodySmall),
      ],
    );
  }
}
