import 'dart:async';

import 'package:aktuel_vitrin_app/data/sources/filter_store.dart';
import 'package:aktuel_vitrin_app/domain/usecases/filter_offers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The on-disk store for the user's filters.
final filterStoreProvider = Provider<FilterStore>((ref) => FilterStore());

/// Holds the store, category, discount, price and sort the user picked.
///
/// The filter survives a restart: it is read once when the list first builds and
/// written back on every change, so the list opens the way it was left.
final class OfferFilterNotifier extends Notifier<OfferFilter> {
  @override
  OfferFilter build() {
    Future<void>.microtask(_restore);
    return const OfferFilter();
  }

  Future<void> _restore() async {
    final saved = await ref.read(filterStoreProvider).read();
    if (saved != null) state = saved;
  }

  /// The active filter.
  OfferFilter get filter => state;

  /// Replaces the whole filter, as the sheet does when it applies.
  // ignore: use_setters_to_change_properties
  void apply(OfferFilter value) => _set(value);

  /// Replaces only the ordering.
  void setSort(OfferSort value) => _set(state.copyWith(sort: value));

  /// Clears every restriction but keeps the ordering.
  void clear() => _set(OfferFilter(sort: state.sort));

  /// Toggles a store slug on or off.
  void toggleStore(String slug) => _set(state.copyWith(store: state.store == slug ? '' : slug));

  void _set(OfferFilter value) {
    state = value;
    unawaited(ref.read(filterStoreProvider).write(value));
  }
}

/// The active filter.
final offerFilterProvider = NotifierProvider<OfferFilterNotifier, OfferFilter>(
  OfferFilterNotifier.new,
);
