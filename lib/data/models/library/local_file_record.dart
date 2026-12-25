import 'package:anthos_app/data/models/library/record_fields.dart';

/// A music file of this device, with the fingerprint computed from it. A file whose size or date
/// of modification changed is read again; the other ones are never read twice.
class LocalFileRecord {
  const LocalFileRecord({
    required this.path,
    required this.fingerprint,
    required this.size,
    required this.modifiedAtMilliseconds,
    required this.isDownloaded,
  });

  final String path;
  final String fingerprint;
  final int size;

  /// Date of the last modification of the file, in milliseconds since 1970.
  final int modifiedAtMilliseconds;

  /// Whether Anthos downloaded the file from the server, in its own folder: the scans of the
  /// music of the device never see it.
  final bool isDownloaded;

  Map<String, Object?> toRecord() {
    return {
      'fingerprint': fingerprint,
      'size': size,
      'modifiedAtMilliseconds': modifiedAtMilliseconds,
      'isDownloaded': isDownloaded,
    };
  }

  /// Reads a file written by [toRecord], null when it is unreadable.
  static LocalFileRecord? fromRecord(String path, Map<String, Object?> record) {
    final fingerprint = readString(record, 'fingerprint');
    if (fingerprint == null) return null;

    return LocalFileRecord(
      path: path,
      fingerprint: fingerprint,
      size: readInt(record, 'size') ?? 0,
      modifiedAtMilliseconds: readInt(record, 'modifiedAtMilliseconds') ?? 0,
      isDownloaded: readBool(record, 'isDownloaded'),
    );
  }
}
