// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';
import 'package:aktuel_vitrin_app/domain/usecases/list_totals.dart';
import 'package:flutter_test/flutter_test.dart';

Offer _offer(String id, String store, double price) => Offer(
  id: id,
  title: id,
  store: store,
  category: 'cleaning',
  price: price,
  image: '',
);

void main() {
  final offers = [
    _offer('bim-milk', 'bim', 30),
    _offer('sok-milk', 'sok', 32),
    _offer('bim-bread', 'bim', 10),
    _offer('a101-bread', 'a101', 12),
    _offer('sok-soap', 'sok', 20),
  ];

  test('prices the list at each chain that carries any of it', () {
    // A line points at one specific offer, so a chain is only priced for the
    // offers it actually publishes; it is never priced for another chain's item.
    final items = [
      const SavedItem(offerId: 'bim-milk', quantity: 2),
      const SavedItem(offerId: 'bim-bread'),
      const SavedItem(offerId: 'sok-soap'),
    ];
    final totals = ListTotals.perChain(items, offers);
    final bim = totals.firstWhere((chain) => chain.store == 'bim');
    final sok = totals.firstWhere((chain) => chain.store == 'sok');
    expect(bim.total, 30 * 2 + 10);
    expect(bim.missing, 1);
    expect(sok.total, 20);
    expect(sok.missing, 2);
    expect(ListTotals.cheapestComplete(items, offers), isNull);
  });

  test('a chain that does not carry an item is never priced for it', () {
    final items = [const SavedItem(offerId: 'sok-soap')];
    final totals = ListTotals.perChain(items, offers);
    expect(totals.map((chain) => chain.store), ['sok']);
    expect(totals.single.total, 20);
  });

  test('complete baskets rank before incomplete ones, then by price', () {
    final items = [
      const SavedItem(offerId: 'bim-milk'),
      const SavedItem(offerId: 'bim-bread'),
    ];
    final totals = ListTotals.perChain(items, offers);
    expect(totals.first.store, 'bim');
    expect(ListTotals.cheapestComplete(items, offers)?.store, 'bim');
  });

  test('no complete basket returns null', () {
    final items = [const SavedItem(offerId: 'sok-soap'), const SavedItem(offerId: 'bim-bread')];
    expect(ListTotals.cheapestComplete(items, offers), isNull);
  });

  test('unknown ids are ignored instead of throwing', () {
    final totals = ListTotals.perChain([const SavedItem(offerId: 'gone')], offers);
    expect(totals, isEmpty);
  });
}
