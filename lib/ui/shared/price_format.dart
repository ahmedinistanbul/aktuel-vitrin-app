import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Formats prices in Turkish lira the way the website does: `299,90 ₺`.
///
/// The number comes first, the lira sign after it, and the separators are Turkish
/// in every language, because the price is in lira and the site prints it that way
/// on its Arabic, English and Turkish pages alike. Digits stay Latin everywhere:
/// Arabic-Indic digits next to a Turkish product name read as two numbering systems
/// to most readers, and a price that looks different from the site is a support
/// question waiting to happen.
abstract final class PriceFormat {
  /// The lira sign, placed after the number like the website does.
  static const String symbol = '₺';

  /// Formats [value] as `299,90 ₺`.
  static String format(double value, Locale locale) {
    final number = NumberFormat('#,##0.00', 'tr').format(value);
    return '$number $symbol';
  }

  /// Formats a price per unit, for example `74,75 ₺/L`.
  static String perUnit(double value, String unit, Locale locale) =>
      '${format(value, locale)}/$unit';
}
