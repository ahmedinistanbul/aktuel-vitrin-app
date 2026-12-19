import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/usecases/search_offers.dart';
import 'package:aktuel_vitrin_app/ui/offers/filter_provider.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The rows the list is showing, already filtered, sorted and searched.
final class VisibleOffers {
  /// Creates the result.
  const VisibleOffers({required this.offers, required this.searchIndex});

  /// Offers in display order.
  final List<Offer> offers;

  /// Search haystacks parallel to [offers].
  final List<String> searchIndex;

  /// An empty result.
  static const VisibleOffers empty = VisibleOffers(offers: [], searchIndex: []);
}

/// Filtering, sorting and searching happen once per input change, not once per
/// widget rebuild: a rebuild triggered by a scroll or a theme change reuses the
/// last result instead of re-scanning 9,254 offers.
final visibleOffersProvider = Provider<VisibleOffers>((ref) {
  final state = ref.watch(offersControllerProvider);
  if (state is! OffersReady) return VisibleOffers.empty;
  final filter = ref.watch(offerFilterProvider);
  final query = ref.watch(searchQueryProvider);
  final filtered = filter.apply(state.offers);
  if (query.isEmpty) {
    return VisibleOffers(
      offers: filtered,
      searchIndex: [for (final offer in filtered) state.searchIndexById[offer.id] ?? ''],
    );
  }
  final matched = SearchOffers.call(
    offers: filtered,
    searchIndex: [for (final offer in filtered) state.searchIndexById[offer.id] ?? ''],
    query: query,
  );
  return VisibleOffers(
    offers: matched,
    searchIndex: [for (final offer in matched) state.searchIndexById[offer.id] ?? ''],
  );
});
