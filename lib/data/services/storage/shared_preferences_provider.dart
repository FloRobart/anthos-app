import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The SharedPreferences of the application, read once before the first screen (see main.dart):
/// the settings and the session are then known without waiting.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Given by main.dart, once read');
});
