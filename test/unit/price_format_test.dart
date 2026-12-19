// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/ui/shared/price_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PriceFormat', () {
    test('uses the Turkish separators and symbol order', () {
      expect(PriceFormat.format(299.9, const Locale('tr')), contains('299,90'));
      expect(PriceFormat.format(299.9, const Locale('tr')), contains('₺'));
    });

    test('uses the English separators', () {
      expect(PriceFormat.format(299.9, const Locale('en')), contains('299.90'));
    });

    test('keeps Latin digits for Arabic, Persian and Urdu', () {
      for (final code in ['ar', 'fa', 'ur']) {
        final formatted = PriceFormat.format(299.9, Locale(code));
        expect(formatted, contains('299'), reason: '$code must keep Latin digits');
        expect(RegExp('[٠-٩۰-۹]').hasMatch(formatted), isFalse);
      }
    });

    test('formats a unit price', () {
      expect(PriceFormat.perUnit(74.75, 'L', const Locale('en')), contains('/L'));
    });
  });
}
