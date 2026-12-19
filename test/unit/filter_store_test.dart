// ignore_for_file: public_member_api_docs
import 'dart:io';

import 'package:aktuel_vitrin_app/data/sources/filter_store.dart';
import 'package:aktuel_vitrin_app/domain/usecases/filter_offers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('filter_store_test'));

  tearDown(() => directory.deleteSync(recursive: true));

  test('no file reads as no saved filter', () async {
    expect(await FilterStore(directory: directory).read(), isNull);
  });

  test('round-trips every field', () async {
    final store = FilterStore(directory: directory);
    await store.write(
      const OfferFilter(
        store: 'bim',
        category: 'cleaning',
        discount: DiscountTier.thirty,
        price: PriceBand.mid,
        sort: OfferSort.cheapest,
      ),
    );
    final read = await store.read();
    expect(read?.store, 'bim');
    expect(read?.category, 'cleaning');
    expect(read?.discount, DiscountTier.thirty);
    expect(read?.price, PriceBand.mid);
    expect(read?.sort, OfferSort.cheapest);
  });

  test('an unknown enum name falls back to the default', () async {
    File('${directory.path}/offer_filter.json').writeAsStringSync(
      '{"schemaVersion": 1, "store": "sok", "sort": "nonsense"}',
    );
    final read = await FilterStore(directory: directory).read();
    expect(read?.store, 'sok');
    expect(read?.sort, OfferSort.smart);
  });

  test('a corrupt file is ignored', () async {
    File('${directory.path}/offer_filter.json').writeAsStringSync('{oops');
    expect(await FilterStore(directory: directory).read(), isNull);
  });
}
