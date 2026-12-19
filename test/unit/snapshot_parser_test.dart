// ignore_for_file: public_member_api_docs
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  group('parseSnapshot', () {
    test('keeps good rows and drops bad ones', () {
      final snapshot = parseFixture([
        row(id: 'a-1', title: 'Süt 1 L', category: 'dairy-breakfast'),
        row(id: ''),
        row(id: 'b-2', title: 'Ekmek', price: 'nope'),
        row(id: 'c-3', title: 'Deterjan', brand: 'Peros'),
      ]);
      expect(snapshot.offers.length, 2);
      expect(snapshot.offers.map((o) => o.id), ['a-1', 'c-3']);
    });

    test('builds a lowercase search index parallel to the offers', () {
      final snapshot = parseFixture([row(id: 'a-1', title: 'SÜT 1 L', brand: 'PINAR')]);
      expect(snapshot.searchIndex.length, snapshot.offers.length);
      expect(snapshot.searchIndex.single, contains('süt 1 l'));
      expect(snapshot.searchIndex.single, contains('pinar'));
    });

    test('marks a snapshot older than 48 hours as stale', () {
      final snapshot = parseFixture([row()]);
      expect(snapshot.isStaleAt(DateTime.utc(2026, 12, 21, 11)), isFalse);
      expect(snapshot.isStaleAt(DateTime.utc(2026, 12, 21, 13)), isTrue);
    });
  });
}
