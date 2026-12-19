import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/usecases/search_offers.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The offers that match a query, computed once per query or catalog change.
///
/// Kept out of `build` so a rebuild for any other reason does not re-scan the
/// whole catalog.
final searchResultsProvider = Provider.autoDispose.family<List<Offer>, String>((ref, query) {
  if (query.isEmpty) return const <Offer>[];
  final state = ref.watch(offersControllerProvider);
  if (state is! OffersReady) return const <Offer>[];
  return SearchOffers.call(offers: state.offers, searchIndex: state.searchIndex, query: query);
});
