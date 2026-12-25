/* Letters with an accent, and the letter they are compared as */
const Map<String, String> _lettersWithoutAccent = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'æ': 'ae',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ø': 'o',
  'œ': 'oe',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
};

/// Writes a text the way it is compared in the searches and the sorts: in lower case, without
/// accents, so that "Élodie" is found with "elodie" and sorted with the "e".
String normalizeSearchText(String text) {
  final lowerCaseText = text.toLowerCase();
  final buffer = StringBuffer();

  for (final character in lowerCaseText.split('')) {
    buffer.write(_lettersWithoutAccent[character] ?? character);
  }

  return buffer.toString();
}
