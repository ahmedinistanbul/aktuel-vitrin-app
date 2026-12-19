// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/usecases/filter_offers.dart';
import 'package:flutter_test/flutter_test.dart';

Offer _offer({
  String id = '',
  String store = 'x',
  String category = 'cleaning',
  double price = 100,
  double? oldPrice,
  double? discount,
}) {
  return Offer(
    id: id,
    title: 'x',
    store: store,
    category: category,
    price: price,
    image: '',
    oldPrice: oldPrice,
    discountPercent: discount,
  );
}

void main() {
  final catalog = [
    _offer(id: 'a', store: 'bim', price: 100, discount: 50),
    _offer(id: 'b', store: 'sok', price: 40, discount: 10),
    _offer(id: 'c', store: 'bim', category: 'dairy-breakfast', price: 250, discount: 30),
    _offer(id: 'd', store: 'a101', price: 75),
  ];

  test('an empty filter keeps everything', () {
    expect(const OfferFilter().apply(catalog).length, 4);
    expect(const OfferFilter().activeCount, 0);
    expect(const OfferFilter().isNarrowed, isFalse);
  });

  test('filters by store and category', () {
    expect(const OfferFilter(store: 'bim').apply(catalog).map((o) => o.id), ['a', 'c']);
    expect(const OfferFilter(category: 'dairy-breakfast').apply(catalog).map((o) => o.id), ['c']);
  });

  test('discount tiers are minimums, and an offer without a discount never matches', () {
    expect(const OfferFilter(discount: DiscountTier.thirty).apply(catalog).map((o) => o.id), [
      'a',
      'c',
    ]);
    expect(const OfferFilter(discount: DiscountTier.fifty).apply(catalog).map((o) => o.id), ['a']);
    expect(const OfferFilter(discount: DiscountTier.twenty).apply(catalog).map((o) => o.id), [
      'a',
      'c',
    ]);
  });

  test('price bands are half-open so a boundary belongs to one band only', () {
    expect(const OfferFilter(price: PriceBand.under50).apply(catalog).map((o) => o.id), ['b']);
    expect(const OfferFilter(price: PriceBand.mid).apply(catalog).map((o) => o.id), ['d']);
    expect(const OfferFilter(price: PriceBand.high).apply(catalog).map((o) => o.id), ['a']);
    expect(const OfferFilter(price: PriceBand.premium).apply(catalog).map((o) => o.id), ['c']);
  });

  test('sorting: biggest discount first, then cheapest, priciest, best match', () {
    expect(const OfferFilter(sort: OfferSort.discount).apply(catalog).map((o) => o.id), [
      'a',
      'c',
      'b',
      'd',
    ]);
    expect(const OfferFilter(sort: OfferSort.cheapest).apply(catalog).map((o) => o.id), [
      'b',
      'd',
      'a',
      'c',
    ]);
    expect(const OfferFilter(sort: OfferSort.priciest).apply(catalog).map((o) => o.id), [
      'c',
      'a',
      'd',
      'b',
    ]);
    // Smart = discount first, then price, so the undiscounted offer lands last.
    expect(const OfferFilter().apply(catalog).last.id, 'd');
  });

  test('a raw Turkish category is matched through its canonical slug', () {
    // 525 offers carry the raw label rather than the canonical slug.
    final raw = [
      _offer(id: 'raw-1', store: 'sok', category: 'Temizlik Ürünleri', price: 10),
      _offer(id: 'raw-2', store: 'sok', price: 20),
    ];
    final matched = const OfferFilter(category: 'cleaning').apply(raw);
    expect(matched.map((o) => o.id), containsAll(['raw-1', 'raw-2']));
  });

  test('counts the active restrictions for the filter pill', () {
    expect(const OfferFilter(store: 'bim', discount: DiscountTier.fifty).activeCount, 2);
    expect(const OfferFilter(sort: OfferSort.cheapest).activeCount, 0);
    expect(const OfferFilter(sort: OfferSort.cheapest).isNarrowed, isFalse);
  });
}
