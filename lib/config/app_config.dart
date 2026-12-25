import 'package:anthos_app/config/assets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Configuration values given at compile time with `--dart-define`, or their fallbacks.
abstract class CompiledAppConfig {
  static const String fallbackAppName = 'Anthos';

  /// The production addresses: the CI and F-Droid build the released APK without any
  /// `--dart-define`. The development gives its local addresses with the .env file (see README.md).
  static const String fallbackAuthUrl = 'https://api.floraccess.florobart.fr';
  static const String fallbackDataUrl = 'https://api.anthos.florobart.fr';

  static const String fallbackLocalization = 'fr_FR';

  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: fallbackAppName,
  );
  static const String authUrl = String.fromEnvironment(
    'AUTH_URL',
    defaultValue: fallbackAuthUrl,
  );
  static const String dataUrl = String.fromEnvironment(
    'DATA_URL',
    defaultValue: fallbackDataUrl,
  );
  static const String localization = String.fromEnvironment(
    'LOCALIZATION',
    defaultValue: fallbackLocalization,
  );
}

/// Global configuration of the application, loaded from the .env file.
class AppConfig {
  static late final String appName;

  /// Address of FlorAccess, which logs the users in.
  static late final String authUrl;

  /// Address of anthos-api, which keeps the library and the music files of the users.
  static late final String dataUrl;
  static late final String localization;
  static String appVersion = 'Inconnue';

  /// Loads the configuration values, in this order of priority:
  /// 1) the optional `.env` file served at runtime and loaded by flutter_dotenv (web)
  /// 2) the values given at compile time with `--dart-define`
  /// 3) the fallback values written above
  static Future<void> load() async {
    final overrides = await _loadRuntimeOverrides();

    appName = _resolveConfigValue(
      key: 'APP_NAME',
      compileTimeValue: CompiledAppConfig.appName,
      overrides: overrides,
    );
    authUrl = _removeTrailingSlash(
      _resolveConfigValue(
        key: 'AUTH_URL',
        compileTimeValue: CompiledAppConfig.authUrl,
        overrides: overrides,
      ),
    );
    dataUrl = _removeTrailingSlash(
      _resolveConfigValue(
        key: 'DATA_URL',
        compileTimeValue: CompiledAppConfig.dataUrl,
        overrides: overrides,
      ),
    );
    localization = _resolveConfigValue(
      key: 'LOCALIZATION',
      compileTimeValue: CompiledAppConfig.localization,
      overrides: overrides,
    );

    await _loadAppVersion();
  }

  /// Loads the configuration values written in the `.env` file, when the application has one.
  static Future<Map<String, String>> _loadRuntimeOverrides() async {
    final overrides = <String, String>{};

    try {
      await dotenv.load(fileName: Assets.webDotEnvPath, isOptional: true);
      overrides.addAll(dotenv.env);
    } catch (error) {
      debugPrint('Failed to load the .env file: $error');
    }

    return overrides;
  }

  static Future<void> _loadAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
    } catch (error) {
      debugPrint('Failed to read the version of the application: $error');
    }
  }

  /// Removes the "/" at the end of an address, so that a path can be added after it.
  static String _removeTrailingSlash(String url) {
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  /// Gives the final value of a configuration key, following the order of priority.
  static String _resolveConfigValue({
    required String key,
    required String compileTimeValue,
    required Map<String, String> overrides,
  }) {
    final runtimeValue = overrides[key]?.trim();
    if (runtimeValue != null && runtimeValue.isNotEmpty) return runtimeValue;

    return compileTimeValue;
  }
}
