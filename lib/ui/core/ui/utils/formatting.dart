/* Texts of the numbers, in French */
const String _narrowNoBreakSpace = ' ';

/// The length of a track: "3:07", or "1:02:45" past an hour.
String formatTrackDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours == 0) return '$minutes:$seconds';

  return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
}

/// The length of a list of tracks: "42 min", "2 h 05 min".
String formatTotalDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours == 0) return '$minutes${_narrowNoBreakSpace}min';

  return '$hours${_narrowNoBreakSpace}h ${minutes.toString().padLeft(2, '0')}${_narrowNoBreakSpace}min';
}

/// A size of file: "820 Ko", "12,4 Mo", "3,1 Go".
String formatByteSize(int bytes) {
  const units = ['o', 'Ko', 'Mo', 'Go', 'To'];
  var value = bytes.toDouble();
  var unitIndex = 0;

  while (value >= 1024 && unitIndex < units.length - 1) {
    value /= 1024;
    unitIndex++;
  }

  final decimals = unitIndex == 0 || value >= 100 ? 0 : 1;
  final number = value.toStringAsFixed(decimals).replaceAll('.', ',');
  return '$number$_narrowNoBreakSpace${units[unitIndex]}';
}

/// A count with its noun, singular or plural: "1 titre", "12 titres".
String pluralize(int count, String singular, String plural) {
  return '$count ${count > 1 ? plural : singular}';
}

/// A name between French quotes: « Ma playlist ».
String quote(String text) => '«$_narrowNoBreakSpace$text$_narrowNoBreakSpace»';
