import 'dart:convert';

import 'package:aktuel_vitrin_app/data/models/offer_dto.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/usecases/search_normalizer.dart';

/// Turns the raw catalog payload into a snapshot. Runs inside an isolate.
OffersSnapshot parseSnapshot(String raw, DateTime fetchedAt, {required bool fromCache}) {
  final decoded = jsonDecode(raw);
  if (decoded is! List) {
    throw const FormatException('catalog payload is not a list');
  }
  final offers = <Offer>[];
  for (final row in decoded) {
    if (row is! Map<String, dynamic>) continue;
    final offer = OfferDto.fromJson(row);
    if (offer != null) offers.add(offer);
  }
  final index = <String>[];
  for (final offer in offers) {
    index.add(
      SearchNormalizer.normalize('${offer.title} ${offer.brand} ${offer.store} ${offer.category}'),
    );
  }
  return OffersSnapshot(
    offers: offers,
    fetchedAt: fetchedAt,
    fromCache: fromCache,
    searchIndex: index,
  );
}
