import 'package:aktuel_vitrin_app/domain/usecases/filter_offers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the store, category, discount, price and sort the user picked.
final class OfferFilterNotifier extends Notifier<OfferFilter> {
  @override
  OfferFilter build() => const OfferFilter();

  /// The active filter.
  OfferFilter get filter => state;

  /// Replaces the whole filter, as the sheet does when it applies.
  // ignore: use_setters_to_change_properties
  void apply(OfferFilter value) => state = value;

  /// Replaces only the ordering.
  void setSort(OfferSort value) => state = state.copyWith(sort: value);

  /// Clears every restriction but keeps the ordering.
  void clear() => state = OfferFilter(sort: state.sort);

  /// Toggles a store slug on or off.
  void toggleStore(String slug) => state = state.copyWith(store: state.store == slug ? '' : slug);
}

/// The active filter.
final offerFilterProvider = NotifierProvider<OfferFilterNotifier, OfferFilter>(
  OfferFilterNotifier.new,
);
