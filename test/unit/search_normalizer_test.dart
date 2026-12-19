// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/domain/usecases/search_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SearchNormalizer', () {
    test('folds Turkish letters so ASCII queries match', () {
      expect(SearchNormalizer.normalize('Süt'), 'sut');
      expect(SearchNormalizer.normalize('ŞOK'), 'sok');
      expect(SearchNormalizer.normalize('İçecek'), 'icecek');
      expect(SearchNormalizer.normalize('IŞIK'), 'isik');
    });

    test('folds Arabic orthographic variants', () {
      expect(SearchNormalizer.normalize('أحمد'), SearchNormalizer.normalize('احمد'));
      expect(SearchNormalizer.normalize('مصطفى'), SearchNormalizer.normalize('مصطفي'));
      expect(SearchNormalizer.normalize('شوكة'), SearchNormalizer.normalize('شوكه'));
    });

    test('strips Arabic diacritics and tatweel', () {
      expect(SearchNormalizer.normalize('مُسْتَوْعَب'), SearchNormalizer.normalize('مستوعب'));
      expect(SearchNormalizer.normalize('مستـــوعب'), SearchNormalizer.normalize('مستوعب'));
    });

    test('collapses whitespace and trims', () {
      expect(SearchNormalizer.normalize('  süt   1   l  '), 'sut 1 l');
    });

    test('returns an empty key for an empty input', () {
      expect(SearchNormalizer.normalize(''), '');
    });
  });
}
