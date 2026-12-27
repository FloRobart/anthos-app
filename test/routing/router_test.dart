import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:anthos_app/routing/router.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /* An unknown address silently opens the library: only a test tells that a page is missing */
  test('knows every page of the settings', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
      ],
    );
    addTearDown(container.dispose);
    final configuration = container.read(routerProvider).configuration;

    const settingsPages = [
      AppRoutes.settings,
      AppRoutes.equalizer,
      AppRoutes.hiddenTracks,
      AppRoutes.failedTransfers,
    ];
    for (final page in settingsPages) {
      expect(
        configuration.findMatch(Uri.parse(page)).isError,
        isFalse,
        reason: page,
      );
    }
  });
}
