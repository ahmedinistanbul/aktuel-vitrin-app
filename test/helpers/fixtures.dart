// ignore_for_file: public_member_api_docs
import 'dart:convert';

import 'package:aktuel_vitrin_app/data/models/snapshot_parser.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/usecases/search_normalizer.dart';

Map<String, Object?> row({
  String id = 'sok-1',
  String title = 'Peros Sıvı Bakım Deterjanı Renkliler 4 L',
  String brand = 'PEROS',
  String store = 'sok',
  String category = 'cleaning',
  Object? price = 299,
  Object? oldPrice,
  Object? discount,
  String image = 'https://images.ceptesok.com/cdn-cgi/image/x.png',
  Map<String, Object?>? unitPrice,
}) {
  return {
    'id': id,
    'title': title,
    'brand': brand,
    'store': store,
    'category': category,
    'price': price,
    if (oldPrice != null) 'old_price': oldPrice,
    if (discount != null) 'discount_pct': discount,
    'image': image,
    if (unitPrice != null) 'unit_price': unitPrice,
  };
}

String rawCatalog(List<Map<String, Object?>> rows) => jsonEncode(rows);

OffersSnapshot snapshotWith(List<Offer> offers, {bool fromCache = false, DateTime? fetchedAt}) {
  return OffersSnapshot(
    offers: offers,
    fetchedAt: fetchedAt ?? DateTime.utc(2026, 12, 19, 12),
    fromCache: fromCache,
    searchIndex: [
      for (final offer in offers)
        SearchNormalizer.normalize(
          '${offer.title} ${offer.brand} ${offer.store} ${offer.category}',
        ),
    ],
  );
}

OffersSnapshot parseFixture(List<Map<String, Object?>> rows) =>
    parseSnapshot(rawCatalog(rows), DateTime.utc(2026, 12, 19, 12), fromCache: false);
