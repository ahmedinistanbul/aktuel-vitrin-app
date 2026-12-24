// Fails when the live catalog publishes a store slug or a category slug the app
// has no words for, which is how a shopper ends up reading "mediamarkt" or
// "Toys" inside an Arabic screen. The frozen digest in test/fixtures only ever
// reports what was true on the date stamped in it; this runs against the live
// catalog on every push, next to the image-host check.
//
// Run: dart run tool/check_catalog_vocabulary.dart
// Exits 1 on drift, 0 when everything is known or the catalog is unreachable
// (a network blip must not fail a build for the wrong reason).
import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';

const String _catalog = 'https://aktuel-vitrin.pages.dev/data/page.json';

Future<void> main() async {
  final client = HttpClient();
  List<dynamic> rows;
  try {
    final request = await client.getUrl(Uri.parse(_catalog));
    final response = await request.close();
    if (response.statusCode != 200) {
      // A guard that exits 0 without looking reports success for not looking.
      stdout.writeln(
        '::warning::catalog answered ${response.statusCode}; the vocabulary check did not run',
      );
      return;
    }
    rows = jsonDecode(await response.transform(utf8.decoder).join()) as List<dynamic>;
  } on Object catch (error) {
    stdout.writeln('::warning::catalog unreachable ($error); the vocabulary check did not run');
    return;
  }

  final stores = <String>{};
  final categories = <String>{};
  for (final row in rows) {
    if (row is! Map) continue;
    final store = row['store'];
    if (store is String && store.isNotEmpty) stores.add(store);
    final category = row['category'];
    if (category is String && category.isNotEmpty) categories.add(category);
  }

  final unknownStores = stores.where((slug) => StoreCatalog.names[slug] == null).toList()..sort();
  final unknownCategories = categories.where((value) => !CategoryCatalog.knows(value)).toList()
    ..sort();

  stdout.writeln('${rows.length} offers, ${stores.length} stores, ${categories.length} categories');
  var failed = false;
  if (unknownStores.isNotEmpty) {
    stdout.writeln(
      '::error::stores with no display name in StoreCatalog.names: ${unknownStores.join(', ')}',
    );
    failed = true;
  }
  if (unknownCategories.isNotEmpty) {
    stdout.writeln(
      '::error::categories with no label table entry in CategoryCatalog: ${unknownCategories.join(', ')}',
    );
    failed = true;
  }
  if (!failed) {
    stdout.writeln('every store and every category is known');
    return;
  }
  exitCode = 1;
}
