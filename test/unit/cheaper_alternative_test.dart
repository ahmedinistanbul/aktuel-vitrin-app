// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/domain/usecases/cheaper_alternative.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  group('CheaperAlternative', () {
    test('finds a cheaper offer in the same category and unit', () {
      final offers = parseFixture([
        row(id: 'a-1', unitPrice: {'value': 74.75, 'unit': 'L'}),
        row(id: 'b-2', store: 'bim', price: 129, unitPrice: {'value': 43, 'unit': 'L'}),
      ]).offers;
      final cheaper = CheaperAlternative.find(offers, offers.first);
      expect(cheaper, isNotNull);
      expect(cheaper!.id, 'b-2');
    });

    test('says nothing when the current offer has no unit price', () {
      final offers = parseFixture([
        row(id: 'a-1', category: 'fruits-vegetables', price: 62.45),
        row(
          id: 'b-2',
          store: 'bim',
          category: 'fruits-vegetables',
          price: 10,
          unitPrice: {'value': 5, 'unit': 'Kg'},
        ),
      ]).offers;
      expect(CheaperAlternative.find(offers, offers.first), isNull);
    });

    test('says nothing across different units', () {
      final offers = parseFixture([
        row(id: 'a-1', price: 100, unitPrice: {'value': 100, 'unit': 'L'}),
        row(id: 'b-2', price: 10, unitPrice: {'value': 10, 'unit': 'Kg'}),
      ]).offers;
      expect(CheaperAlternative.find(offers, offers.first), isNull);
    });

    test('says nothing across different categories', () {
      final offers = parseFixture([
        row(id: 'a-1', price: 100, unitPrice: {'value': 100, 'unit': 'L'}),
        row(id: 'b-2', category: 'drinks', price: 10, unitPrice: {'value': 10, 'unit': 'L'}),
      ]).offers;
      expect(CheaperAlternative.find(offers, offers.first), isNull);
    });

    test('treats a raw Turkish category as the same aisle', () {
      final offers = parseFixture([
        row(
          id: 'a-1',
          category: 'Temizlik Ürünleri',
          price: 100,
          unitPrice: {'value': 100, 'unit': 'L'},
        ),
        row(id: 'b-2', price: 50, unitPrice: {'value': 50, 'unit': 'L'}),
      ]).offers;
      expect(CheaperAlternative.find(offers, offers.first)?.id, 'b-2');
    });

    test('picks the cheapest qualifying offer', () {
      final offers = parseFixture([
        row(id: 'a-1', price: 300, unitPrice: {'value': 100, 'unit': 'L'}),
        row(id: 'b-2', price: 80, unitPrice: {'value': 80, 'unit': 'L'}),
        row(id: 'c-3', price: 40, unitPrice: {'value': 40, 'unit': 'L'}),
      ]).offers;
      expect(CheaperAlternative.find(offers, offers.first)?.id, 'c-3');
    });
  });
}
