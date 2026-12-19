import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/usecases/search_normalizer.dart';

/// Filters a snapshot by a free-text query over title, brand, store and category.
abstract final class SearchOffers {
  /// Returns the offers whose search haystack contains every token of [query].
  ///
  /// An empty query returns [offers] unchanged, so the list never flickers.
  static List<Offer> call({
    required List<Offer> offers,
    required List<String> searchIndex,
    required String query,
    int limit = 200,
  }) {
    final tokens = SearchNormalizer.normalize(query).split(' ').where((t) => t.isNotEmpty);
    if (tokens.isEmpty) return offers;
    final results = <Offer>[];
    for (var i = 0; i < offers.length; i++) {
      final haystack = searchIndex[i];
      var matches = true;
      for (final token in tokens) {
        if (!haystack.contains(token)) {
          matches = false;
          break;
        }
      }
      if (matches) {
        results.add(offers[i]);
        if (results.length >= limit) break;
      }
    }
    return results;
  }
}
