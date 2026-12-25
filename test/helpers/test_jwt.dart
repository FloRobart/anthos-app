import 'dart:convert';

/// A JWT of [email] that expires in one hour. Its signature is false: the application never
/// checks it.
String buildTestJwt(String email) {
  final expiration = DateTime.now().add(const Duration(hours: 1));
  final payload = {
    'email': email,
    'exp': expiration.millisecondsSinceEpoch ~/ 1000,
  };

  return [
    _encodePart({'alg': 'HS256'}),
    _encodePart(payload),
    'signature',
  ].join('.');
}

String _encodePart(Map<String, Object> content) {
  return base64Url.encode(utf8.encode(jsonEncode(content)));
}
