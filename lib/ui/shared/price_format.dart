import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Formats prices in Turkish lira for the active locale.
///
/// Decision: every locale shows Latin digits, because the price is in lira and
/// Arabic-Indic digits next to a Turkish product name read as two different
/// numbering systems to most readers. Grouping and decimal separators do follow
/// the locale, so `tr` shows `₺299,00` and `en` shows `₺299.00`.
abstract final class PriceFormat {
  /// Locales that must keep Latin digits even though their default numbering
  /// system is Arabic-Indic.
  static const Set<String> _latinDigitsLocales = {'ar', 'fa', 'ur'};

  /// Formats [value] for [locale].
  static String format(double value, Locale locale) {
    final code = _latinDigitsLocales.contains(locale.languageCode) ? 'en' : locale.languageCode;
    return NumberFormat.currency(locale: code, symbol: '₺', decimalDigits: 2).format(value);
  }

  /// Formats a price per unit, for example `₺74.75/L`.
  static String perUnit(double value, String unit, Locale locale) =>
      '${format(value, locale)}/$unit';
}
