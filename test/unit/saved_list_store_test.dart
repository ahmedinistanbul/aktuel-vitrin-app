// ignore_for_file: public_member_api_docs
import 'dart:io';

import 'package:aktuel_vitrin_app/data/sources/saved_list_store.dart';
import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('saved_list_test'));

  tearDown(() => directory.deleteSync(recursive: true));

  test('an absent file reads as an empty list', () async {
    expect(await SavedListStore(directory: directory).read(), isEmpty);
  });

  test('round-trips the list with quantities', () async {
    final store = SavedListStore(directory: directory);
    await store.write([
      const SavedItem(offerId: 'sok-1', quantity: 3),
      const SavedItem(offerId: 'bim-2'),
    ]);
    final read = await store.read();
    expect(read.map((item) => item.offerId), ['sok-1', 'bim-2']);
    expect(read.first.quantity, 3);
  });

  test('a corrupt file is ignored, not thrown', () async {
    File('${directory.path}/saved_list.json').writeAsStringSync('{not json');
    expect(await SavedListStore(directory: directory).read(), isEmpty);
  });

  test('a different schema version is discarded', () async {
    File('${directory.path}/saved_list.json')
        .writeAsStringSync('{"schemaVersion": 99, "items": [{"id": "x", "q": 1}]}');
    expect(await SavedListStore(directory: directory).read(), isEmpty);
  });

  test('a row with no id is dropped', () async {
    File('${directory.path}/saved_list.json')
        .writeAsStringSync('{"schemaVersion": 1, "items": [{"q": 2}, {"id": "ok", "q": 1}]}');
    final read = await SavedListStore(directory: directory).read();
    expect(read.single.offerId, 'ok');
  });
}
