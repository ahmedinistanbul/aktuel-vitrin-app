// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/data/models/offer_dto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  group('OfferDto', () {
    test('maps a complete row', () {
      final offer = OfferDto.fromJson(row());
      expect(offer, isNotNull);
      expect(offer!.id, 'sok-1');
      expect(offer.price, 299);
      expect(offer.brand, 'PEROS');
      expect(offer.store, 'sok');
    });

    test('drops a row without an id', () {
      expect(OfferDto.fromJson(row(id: '')), isNull);
    });

    test('drops a row whose price is not a number', () {
      expect(OfferDto.fromJson(row(price: 'free')), isNull);
      expect(OfferDto.fromJson(row(price: null)), isNull);
    });

    test('accepts a comma decimal price string', () {
      expect(OfferDto.fromJson(row(price: '299,90'))!.price, 299.9);
    });

    test('drops a non-finite price', () {
      expect(OfferDto.fromJson(row(price: double.nan)), isNull);
      expect(OfferDto.fromJson(row(price: double.infinity)), isNull);
    });

    test('truncates a hostile long title to 300 characters', () {
      final offer = OfferDto.fromJson(row(title: 'A' * 5000));
      expect(offer!.title.length, 300);
    });

    test('drops an image url longer than 2000 characters', () {
      final offer = OfferDto.fromJson(row(image: 'https://x.test/${'a' * 3000}'));
      expect(offer!.image, isEmpty);
    });

    test('keeps unknown fields out and tolerates missing optional ones', () {
      final offer = OfferDto.fromJson({...row(), 'brand': null, 'unit': 42});
      expect(offer!.brand, isEmpty);
      expect(offer.unit, isEmpty);
    });
  });
}
