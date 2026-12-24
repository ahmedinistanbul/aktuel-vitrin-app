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

    test('is deterministic, neutral for unbranded stores, and has no dead entries', () {
      expect(StoreBadge.backgroundFor('sok'), StoreBadge.backgroundFor('sok'));

      // A store with a published palette gets it; every other store gets the
      // neutral badge rather than an invented colour. Chains that genuinely share
      // a red (BİM, Bizim Toptan, Hakmar Express) are allowed to share it, so the
      // assertion is per store, not "all colours are distinct".
      for (final slug in StoreCatalog.names.keys) {
        final expected = StoreBadge.brandColours[slug] ?? StoreBadge.neutral;
        expect(StoreBadge.backgroundFor(slug), expected, reason: slug);
      }

      final dead = StoreBadge.brandColours.keys.where(
        (slug) => !StoreCatalog.names.containsKey(slug),
      );
      expect(dead, isEmpty, reason: 'brand colours for unknown stores: $dead');
    });

    test('white on white is the known bad case the rule prevents', () {
      expect(StoreBadge.contrastRatio(Colors.white, Colors.white), 1);
    });
  });
}
