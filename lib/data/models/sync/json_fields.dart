/* Readers of the fields of the JSON answers of anthos-api. A missing or invalid required field
   throws a FormatException: the whole page is refused rather than written wrong in the library */

String readRequiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;

  throw FormatException('Missing text "$key"');
}

String? readOptionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is String ? value : null;
}

int readRequiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();

  throw FormatException('Missing number "$key"');
}

int? readOptionalInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is num ? value.toInt() : null;
}

double readRequiredDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toDouble();

  throw FormatException('Missing number "$key"');
}

bool readRequiredBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;

  throw FormatException('Missing boolean "$key"');
}

DateTime readRequiredDate(Map<String, dynamic> json, String key) {
  final date = readOptionalDate(json, key);
  if (date != null) return date;

  throw FormatException('Missing date "$key"');
}

/// A date written in ISO 8601 by the server, in UTC.
DateTime? readOptionalDate(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) return null;

  return DateTime.parse(value).toUtc();
}

/// A list of JSON objects, empty when missing.
List<Map<String, dynamic>> readObjectList(
  Map<String, dynamic> json,
  String key,
) {
  final value = json[key];
  if (value is! List) return const [];

  return [
    for (final item in value)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}

/// A date as the server reads it: ISO 8601, in UTC.
String writeDate(DateTime date) => date.toUtc().toIso8601String();
