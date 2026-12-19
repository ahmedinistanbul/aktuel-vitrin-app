/// Folds text into a search key that ignores case, Turkish dotted/dotless I,
/// Latin diacritics and Arabic/Persian orthographic variants.
///
/// Why: the catalog is Turkish ("Süt", "Şok", "İçecek") and the readers search
/// in Arabic, Persian or plain ASCII ("sut", "sok", "شوك"). Naive lowercasing
/// keeps `İ`, `ı`, `ş` and `ç`, so those queries silently miss.
abstract final class SearchNormalizer {
  static const Map<String, String> _latin = {
    'ı': 'i',
    'İ': 'i',
    'i̇': 'i',
    'ş': 's',
    'Ş': 's',
    'ç': 'c',
    'Ç': 'c',
    'ğ': 'g',
    'Ğ': 'g',
    'ö': 'o',
    'Ö': 'o',
    'ü': 'u',
    'Ü': 'u',
    'â': 'a',
    'î': 'i',
    'û': 'u',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'á': 'a',
    'à': 'a',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ñ': 'n',
    'ä': 'a',
    'ë': 'e',
    'ï': 'i',
    'ô': 'o',
    'œ': 'oe',
    'æ': 'ae',
    'ß': 'ss',
  };

  static const Map<String, String> _arabic = {
    'أ': 'ا',
    'إ': 'ا',
    'آ': 'ا',
    'ٱ': 'ا',
    'ى': 'ي',
    'ئ': 'ي',
    'ؤ': 'و',
    'ة': 'ه',
    'ک': 'ك',
    'ی': 'ي',
    'ۀ': 'ه',
    'پ': 'ب',
    'چ': 'ج',
    'ژ': 'ز',
    'گ': 'ك',
    'ڤ': 'ف',
  };

  static final RegExp _arabicMarks = RegExp(
    '[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
  );
  static final RegExp _spaces = RegExp(r'\s+');

  /// Returns the folded, whitespace-collapsed key for [input].
  static String normalize(String input) {
    if (input.isEmpty) return '';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      if (_arabicMarks.hasMatch(char)) continue;
      buffer.write(_latin[char] ?? _arabic[char] ?? char);
    }
    return buffer.toString().toLowerCase().replaceAll(_spaces, ' ').trim();
  }
}
