import 'package:intl/intl.dart' hide Bidi;
import 'package:material_ui/material_ui.dart';

/// Formats a timestamp in the reader's language with Latin digits.
///
/// The month name follows the interface language, the digits do not: an Arabic
/// date printed with Arabic-Indic digits next to Turkish product names and
/// Latin prices reads as two numbering systems on one screen. The site prints
/// Latin digits everywhere, so the app does too.
String formatDateTime(DateTime value, Locale locale) {
  final text = DateFormat.yMMMd(locale.toLanguageTag()).add_Hm().format(value);
  return latinDigits(text);
}

/// Replaces Arabic-Indic and Eastern Arabic-Indic digits with Latin ones.
String latinDigits(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + (rune - 0x0660));
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + (rune - 0x06F0));
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}
