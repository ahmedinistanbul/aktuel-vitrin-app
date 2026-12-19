// ignore_for_file: public_member_api_docs
import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the app against the site moving under it.
///
/// The digest is a snapshot of every store slug and every category value the live
/// catalog published on 2026-12-19 (20 stores, 59 values, 9,254 offers). If the
/// site adds a store or a raw Turkish category the app does not know, this test
/// fails here instead of shipping a blank label to a user.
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

  test('every category value resolves to a canonical slug with a label', () {
    for (final value in categories) {
      final canonical = CategoryCatalog.canonical(value);
      expect(canonical, isNotEmpty, reason: 'empty canonical for "$value"');
      for (final locale in ['ar', 'tr', 'en']) {
        expect(
          CategoryCatalog.labelOf(value, locale),
          isNotEmpty,
          reason: 'no $locale label for "$value"',
        );
      }
    }
  });

  test('raw Turkish category values are mapped, not shown raw', () {
    final raw = categories.where((value) => !RegExp(r'^[a-z0-9-]+$').hasMatch(value));
    expect(raw, isNotEmpty, reason: 'the fixture should contain raw values');
    final unmapped = raw
        .where((value) => !CategoryCatalog.rawToCanonical.containsKey(value))
        .toList();
    expect(unmapped, isEmpty, reason: 'raw values with no mapping: $unmapped');
  });
}
