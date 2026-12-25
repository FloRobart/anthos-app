import 'package:anthos_app/data/repositories/auth/auth_repository_impl.dart';
import 'package:anthos_app/data/repositories/auth/auth_repository_local.dart';
import 'package:anthos_app/data/repositories/auth/auth_repository_remote.dart';
import 'package:anthos_app/data/services/api/auth/auth_api_client.dart';
import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/data/services/auth/library_owner.dart';
import 'package:anthos_app/data/services/storage/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remote: AuthRepositoryRemote(
      authApiClient: ref.read(authApiClientProvider),
    ),
    local: AuthRepositoryLocal(
      preferences: ref.read(sharedPreferencesProvider),
    ),
    globalAuthNotifier: ref.read(authNotifierProvider.notifier),
    libraryOwner: ref.read(libraryOwnerProvider),
  );
});

/// Repository of the login with FlorAccess.
abstract class AuthRepository {
  Future<void> requestLoginCode(String email);
  Future<void> confirmLoginCode(String secret);
  String? getEmail();
}
