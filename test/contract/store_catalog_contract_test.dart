// ignore_for_file: public_member_api_docs
import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the app against the site moving under it.
///
/// The digest is a snapshot of every store slug and every category value the live
/// catalog published on 2026-12-24 (30 stores, 21 values, 19,178 offers). If the
/// site adds a store or a category the app does not know, this test fails here
/// instead of shipping a raw id to a user as a shop name.
///
/// The snapshot is frozen, so it only reports what was true on that date. The
/// live guards are tool/check_image_hosts.dart and the analyze job.
void main() {
  final digest = jsonDecode(
    File('test/fixtures/live_snapshot_digest.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final stores = (digest['stores'] as List<dynamic>).cast<String>();
  final categories = (digest['categories'] as List<dynamic>).cast<String>();

  test('every store slug in the live catalog has a display name', () {
    final missing = stores.where((slug) => StoreCatalog.names[slug] == null).toList();
    expect(missing, isEmpty, reason: 'unknown store slugs: $missing');
  });

  test('every category value in the live catalog is one the app can label', () {
    for (final value in categories) {
      final canonical = CategoryCatalog.canonical(value);
      expect(canonical, isNotEmpty, reason: 'empty canonical for "$value"');
      // Membership, not non-emptiness. `labelOf` falls back to a prettified slug,
      // so "is the label non-empty" passed for `toys` while the app was rendering
      // the English word "Toys" inside Arabic and Turkish screens.
      expect(
        CategoryCatalog.knows(value),
        isTrue,
        reason: '"$value" resolves to "$canonical", which has no label table entry',
      );
      for (final locale in ['ar', 'tr', 'en']) {
        expect(
          CategoryCatalog.labelOf(value, locale),
          isNotEmpty,
          reason: 'no $locale label for "$value"',
        );
      }
    }
  });

  test('any category value that is not a canonical slug is mapped, not shown raw', () {
    // On 2026-12-24 the site stopped publishing raw Turkish values entirely and
    // moved to 21 canonical slugs, so this list is empty today. The assertion is
    // about the mapping, not about the list being non-empty: requiring raw values
    // would fail on a catalogue that is cleaner than the one that wrote the test.
    final raw = categories.where((value) => !RegExp(r'^[a-z0-9-]+$').hasMatch(value));
    final unmapped = raw
        .where((value) => !CategoryCatalog.rawToCanonical.containsKey(value))
        .toList();
    expect(unmapped, isEmpty, reason: 'raw values with no mapping: $unmapped');
  });
}
