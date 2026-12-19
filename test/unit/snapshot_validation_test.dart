// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/data/models/offer_dto.dart';
import 'package:aktuel_vitrin_app/data/models/snapshot_validation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

void main() {
  List<dynamic> offers(List<Map<String, Object?>> rows) => rows.map(OfferDto.fromJson).toList();

  group('SnapshotValidation', () {
    test('accepts a healthy payload', () {
      final parsed = offers([row(id: 'a-1'), row(id: 'b-2')]).cast<dynamic>();
      expect(SnapshotValidation.check(parsed.cast()), isNull);
    });

    test('rejects an empty payload', () {
      expect(SnapshotValidation.check(const []), SnapshotRejection.empty);
    });

    test('rejects duplicate ids', () {
      final parsed = offers([row(id: 'a-1'), row(id: 'a-1')]);
      expect(SnapshotValidation.check(parsed.cast()), SnapshotRejection.duplicateIds);
    });

    test('rejects a price the site cannot publish', () {
      final parsed = offers([row(id: 'a-1', price: 9999999)]);
      expect(SnapshotValidation.check(parsed.cast()), SnapshotRejection.absurdValue);
      final zero = offers([row(id: 'a-1', price: 0)]);
      expect(SnapshotValidation.check(zero.cast()), SnapshotRejection.absurdValue);
    });

    test('rejects a sharp drop against the last good snapshot', () {
      final parsed = offers([row(id: 'a-1'), row(id: 'b-2')]);
      expect(
        SnapshotValidation.check(parsed.cast(), previousCount: 100),
        SnapshotRejection.countDrop,
      );
      expect(SnapshotValidation.check(parsed.cast(), previousCount: 2), isNull);
    });
  });
}
