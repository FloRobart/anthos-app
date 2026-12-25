import 'dart:convert';

/// Reads the content (payload) of a JWT, without checking its signature: only the server can
/// check it. The application only reads its expiry date and the email of the user.
class JwtPayload {
  const JwtPayload._(this._claims);

  final Map<String, dynamic> _claims;

  /// Decodes the payload of a JWT. Returns null if the JWT is malformed, instead of throwing: an
  /// unreadable JWT in the storage must not block the start of the application.
  static JwtPayload? tryParse(String jwt) {
    final parts = jwt.split('.');
    if (parts.length != 3) return null;

    try {
      final decodedPayload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(decodedPayload);
      if (claims is! Map<String, dynamic>) return null;

      return JwtPayload._(claims);
    } on FormatException {
      return null;
    }
  }

  /// Email of the user, if the JWT holds it.
  String? get email {
    final email = _claims['email'];
    return email is String ? email : null;
  }

  /// Number of seconds before the JWT expires, 0 if it has no expiry date.
  int secondsBeforeExpiration({DateTime? now}) {
    final expiration = _claims['exp'];
    if (expiration is! num) return 0;

    final currentSeconds =
        (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    return expiration.toInt() - currentSeconds;
  }
}
