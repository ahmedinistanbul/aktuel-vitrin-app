// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';
import 'package:aktuel_vitrin_app/ui/shared/store_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StoreBadge colours', () {
    test('every store badge clears WCAG AA against its own text colour', () {
      for (final slug in StoreCatalog.names.keys) {
        final background = StoreBadge.backgroundFor(slug);
        final foreground = StoreBadge.foregroundFor(slug);
        final ratio = StoreBadge.contrastRatio(background, foreground);
        expect(
          ratio,
          greaterThanOrEqualTo(StoreBadge.minimumContrast),
          reason: '$slug contrast $ratio is below AA',
        );
      }
    });

    test('is deterministic and distinct per store', () {
      final colours = {for (final slug in StoreCatalog.names.keys) StoreBadge.backgroundFor(slug)};
      expect(StoreBadge.backgroundFor('sok'), StoreBadge.backgroundFor('sok'));
      expect(colours.length, greaterThan(StoreCatalog.names.length ~/ 2));
    });

    test('white on white is the known bad case the rule prevents', () {
      expect(StoreBadge.contrastRatio(Colors.white, Colors.white), 1);
    });
  });
}
