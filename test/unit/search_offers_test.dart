// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/domain/usecases/search_offers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  final snapshot = parseFixture([
    row(id: 'a-1', title: 'Peros Sıvı Deterjan'),
    row(id: 'b-2', title: 'Süt Tam Yağlı', brand: 'PINAR', store: 'bim'),
    row(id: 'c-3', title: 'Ekmek Tam Buğday', brand: 'UNO', store: 'migros'),
  ]);

  group('SearchOffers', () {
    test('returns every offer for an empty query', () {
      final result = SearchOffers.call(
        offers: snapshot.offers,
        searchIndex: snapshot.searchIndex,
        query: '   ',
      );
      expect(result.length, 3);
    });

    test('finds by title, case-insensitively', () {
      final result = SearchOffers.call(
        offers: snapshot.offers,
        searchIndex: snapshot.searchIndex,
        query: 'DETERJAN',
      );
      expect(result.single.id, 'a-1');
    });

    test('requires every token to match', () {
      final result = SearchOffers.call(
        offers: snapshot.offers,
        searchIndex: snapshot.searchIndex,
        query: 'tam ekmek',
      );
      expect(result.single.id, 'c-3');
    });

    test('matches on store slug', () {
      final result = SearchOffers.call(
        offers: snapshot.offers,
        searchIndex: snapshot.searchIndex,
        query: 'migros',
      );
      expect(result.single.id, 'c-3');
    });

    test('returns nothing for an unknown term', () {
      final result = SearchOffers.call(
        offers: snapshot.offers,
        searchIndex: snapshot.searchIndex,
        query: 'zzzz',
      );
      expect(result, isEmpty);
    });

    test('stops at the result limit', () {
      final result = SearchOffers.call(
        offers: snapshot.offers,
        searchIndex: snapshot.searchIndex,
        query: 'tam',
        limit: 1,
      );
      expect(result.length, 1);
    });
  });
}
