/* Readers of the fields of a record of the database. A record written by a former version of the
   application may miss a field, or hold another type: the default value is used then, instead of
   losing the whole library */

String? readString(Map<String, Object?> record, String key) {
  final value = record[key];
  return value is String ? value : null;
}

int? readInt(Map<String, Object?> record, String key) {
  final value = record[key];
  return value is num ? value.toInt() : null;
}

double? readDouble(Map<String, Object?> record, String key) {
  final value = record[key];
  return value is num ? value.toDouble() : null;
}

bool readBool(Map<String, Object?> record, String key) {
  return record[key] == true;
}

/// A date written as milliseconds since 1970, in UTC.
DateTime? readDate(Map<String, Object?> record, String key) {
  final milliseconds = readInt(record, key);
  if (milliseconds == null) return null;

  return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
}

int? writeDate(DateTime? date) => date?.millisecondsSinceEpoch;
