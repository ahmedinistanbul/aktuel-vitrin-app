import 'dart:io';

import 'package:aktuel_vitrin_app/data/sources/locale_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('locale_store'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('returns null before anything is stored', () async {
    expect(await LocaleStore(directory: dir).read(), isNull);
  });

  test('round-trips a language tag', () async {
    final store = LocaleStore(directory: dir);
    await store.write('tr');
    expect(await LocaleStore(directory: dir).read(), 'tr');
  });

  test('ignores a file from an older schema', () async {
    File('${dir.path}/locale.json').writeAsStringSync('{"schemaVersion":0,"locale":"tr"}');
    expect(await LocaleStore(directory: dir).read(), isNull);
  });

  test('ignores a corrupt file instead of throwing', () async {
    File('${dir.path}/locale.json').writeAsStringSync('not json');
    expect(await LocaleStore(directory: dir).read(), isNull);
  });
}
