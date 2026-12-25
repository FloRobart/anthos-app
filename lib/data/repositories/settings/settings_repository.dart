import 'package:anthos_app/config/shared_preferences_keys.dart';
import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:anthos_app/domain/models/settings/app_settings.dart';
import 'package:anthos_app/domain/models/tracks/track_sort.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provides the [SettingsRepository].
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final repository = SettingsRepository(
    preferences: ref.read(sharedPreferencesProvider),
  );
  ref.onDispose(repository.dispose);

  return repository;
});

/// Keeps the settings of the application on this device.
class SettingsRepository {
  SettingsRepository({required this.preferences})
    : _settings = BehaviorSubject.seeded(_read(preferences));

  final SharedPreferences preferences;
  final BehaviorSubject<AppSettings> _settings;

  AppSettings get settings => _settings.value;

  /// The settings at each change, starting with the current ones.
  Stream<AppSettings> get changes => _settings.stream;

  /// Changes the settings, then writes them.
  Future<void> update(AppSettings Function(AppSettings settings) change) async {
    final newSettings = change(settings);
    if (newSettings == settings) return;

    _settings.add(newSettings);
    await _write(newSettings);
  }

  void dispose() => _settings.close();

  static AppSettings _read(SharedPreferences preferences) {
    return AppSettings(
      crossfade: Duration(
        milliseconds:
            preferences.getInt(SharedPreferencesKeys.crossfadeMilliseconds) ??
            0,
      ),
      isEqualizerEnabled:
          preferences.getBool(SharedPreferencesKeys.isEqualizerEnabled) ??
          false,
      equalizerGains: [
        for (final gain
            in preferences.getStringList(
                  SharedPreferencesKeys.equalizerGains,
                ) ??
                const <String>[])
          double.tryParse(gain) ?? 0,
      ],
      isUploadEnabled:
          preferences.getBool(SharedPreferencesKeys.isUploadEnabled) ?? true,
      isDownloadEnabled:
          preferences.getBool(SharedPreferencesKeys.isDownloadEnabled) ?? true,
      areMeteredTransfersAllowed:
          preferences.getBool(
            SharedPreferencesKeys.areMeteredTransfersAllowed,
          ) ??
          false,
      musicFolders: preferences.getStringList(
        SharedPreferencesKeys.musicFolders,
      ),
      trackSort: TrackSort.fromName(
        preferences.getString(SharedPreferencesKeys.trackSort),
      ),
    );
  }

  Future<void> _write(AppSettings settings) async {
    await preferences.setInt(
      SharedPreferencesKeys.crossfadeMilliseconds,
      settings.crossfade.inMilliseconds,
    );
    await preferences.setBool(
      SharedPreferencesKeys.isEqualizerEnabled,
      settings.isEqualizerEnabled,
    );
    await preferences.setStringList(SharedPreferencesKeys.equalizerGains, [
      for (final gain in settings.equalizerGains) gain.toString(),
    ]);
    await preferences.setBool(
      SharedPreferencesKeys.isUploadEnabled,
      settings.isUploadEnabled,
    );
    await preferences.setBool(
      SharedPreferencesKeys.isDownloadEnabled,
      settings.isDownloadEnabled,
    );
    await preferences.setBool(
      SharedPreferencesKeys.areMeteredTransfersAllowed,
      settings.areMeteredTransfersAllowed,
    );
    await preferences.setString(
      SharedPreferencesKeys.trackSort,
      settings.trackSort.name,
    );
    await _writeMusicFolders(settings.musicFolders);
  }

  Future<void> _writeMusicFolders(List<String>? musicFolders) async {
    if (musicFolders == null) {
      await preferences.remove(SharedPreferencesKeys.musicFolders);
      return;
    }

    await preferences.setStringList(
      SharedPreferencesKeys.musicFolders,
      musicFolders,
    );
  }
}
