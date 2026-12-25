/// Email address: the server of authentication makes the complete check. Returns the message of
/// the error, or null when the value is valid.
String? validateEmail(String? value) {
  final trimmedValue = value?.trim() ?? '';
  if (trimmedValue.isEmpty) return 'L\'adresse email est obligatoire';

  final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  if (!emailPattern.hasMatch(trimmedValue)) return 'Adresse email invalide';

  return null;
}
