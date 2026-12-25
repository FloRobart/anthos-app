import 'package:anthos_app/data/repositories/auth/auth_repository.dart';
import 'package:anthos_app/data/repositories/auth/auth_repository_local.dart';
import 'package:anthos_app/data/repositories/auth/auth_repository_remote.dart';
import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/data/services/auth/jwt_payload.dart';
import 'package:anthos_app/data/services/auth/library_owner.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.remote,
    required this.local,
    required this.globalAuthNotifier,
    required this.libraryOwner,
  });

  final AuthRepositoryRemote remote;
  final AuthRepositoryLocal local;
  final AuthManager globalAuthNotifier;
  final LibraryOwner libraryOwner;

  /// Asks for a login code for the email, then keeps the email and the token of the code.
  @override
  Future<void> requestLoginCode(String email) async {
    /* Saved first: the login form shows it again, even if the request fails */
    await local.saveEmail(email);

    final String token = await remote.requestLoginCode(email);
    await local.saveLoginToken(token);
  }

  /// Confirms the code received by email, then logs the user in with the JWT obtained. The
  /// library is given to its account before the synchronisation starts.
  @override
  Future<void> confirmLoginCode(String secret) async {
    final String email = local.getEmail() ?? '';
    final String token = local.getLoginToken() ?? '';

    final String jwt = await remote.confirmLoginCode(email, token, secret);
    await libraryOwner.giveTo(JwtPayload.tryParse(jwt)?.email ?? email);
    await globalAuthNotifier.login(jwt);

    /* Useless once the user is logged in. It is kept after a wrong code, so that the user can try again */
    await local.deleteLoginToken();
  }

  /// The email of the last login request.
  @override
  String? getEmail() => local.getEmail();
}
