import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/domain/usecases/filter_offers.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Keeps the user's filters on the device so the list opens the way they left it.
final class FilterStore {
  /// Creates the store, optionally against a fixed directory (tests).
  FilterStore({Directory? directory}) : _directoryOverride = directory;

  /// Bumped when the stored shape changes; older files are ignored.
  static const int schemaVersion = 1;
  static const String _fileName = 'offer_filter.json';

  final Directory? _directoryOverride;

  /// The store is a mobile feature; the web build keeps its list in memory.
  bool get isSupported => !kIsWeb || _directoryOverride != null;

  Future<File> _file() async {
    final directory = _directoryOverride ?? await getApplicationSupportDirectory();
    return File('${directory.path}/$_fileName');
  }

  /// Reads the saved filter, or `null` when there is none this build understands.
  Future<OfferFilter?> read() async {
    if (!isSupported) return null;
    try {
      final file = await _file();
      if (!file.existsSync()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['schemaVersion'] != schemaVersion) return null;
      return OfferFilter(
        store: decoded['store'] as String? ?? '',
        category: decoded['category'] as String? ?? '',
        discount: _enumByName(DiscountTier.values, decoded['discount']) ?? DiscountTier.any,
        price: _enumByName(PriceBand.values, decoded['price']) ?? PriceBand.any,
        sort: _enumByName(OfferSort.values, decoded['sort']) ?? OfferSort.smart,
      );
    } on Object {
      // A corrupt filter must not stop the list from opening.
      return null;
    }
  }

  /// Writes the filter atomically.
  Future<void> write(OfferFilter filter) async {
    if (!isSupported) return;
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(
      jsonEncode({
        'schemaVersion': schemaVersion,
        'store': filter.store,
        'category': filter.category,
        'discount': filter.discount.name,
        'price': filter.price.name,
        'sort': filter.sort.name,
      }),
      flush: true,
    );
    await temporary.rename(file.path);
  }

  static T? _enumByName<T extends Enum>(List<T> values, Object? name) {
    if (name is! String) return null;
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
