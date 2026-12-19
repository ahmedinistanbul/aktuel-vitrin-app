/// Wraps a run of text in Unicode isolates so it keeps its own direction inside
/// a sentence written in another direction.
///
/// A Turkish product name (`Peros Sıvı Bakım Deterjanı 4 L`) placed in an Arabic
/// sentence reorders its trailing digits and punctuation without this: the `4 L`
/// jumps to the wrong end of the name. U+2068 (FIRST STRONG ISOLATE) and U+2069
/// (POP DIRECTIONAL ISOLATE) tell the renderer to lay the run out on its own.
abstract final class Bidi {
  /// U+2068 FIRST STRONG ISOLATE.
  static const String fsi = '\u2068';

  /// U+2069 POP DIRECTIONAL ISOLATE.
  static const String pdi = '\u2069';

  /// Returns [text] wrapped in isolates.
  static String isolate(String text) {
    if (text.isEmpty) return text;
    return '$fsi$text$pdi';
  }
}
