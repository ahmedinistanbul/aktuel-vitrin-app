import 'dart:io';

import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/data/sources/locale_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('locale_choice'));
  tearDown(() => dir.deleteSync(recursive: true));

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [localeStoreProvider.overrideWithValue(LocaleStore(directory: dir))],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('opens in Arabic when nothing is stored', () async {
    final c = container();
    await c.read(localeProvider.notifier).ready;
    expect(c.read(localeProvider), const Locale('ar'));
  });

  test('restores the stored choice', () async {
    await LocaleStore(directory: dir).write('tr');
    final c = container();
    await c.read(localeProvider.notifier).ready;
    expect(c.read(localeProvider), const Locale('tr'));
  });

  test('keeps a new choice on the device', () async {
    final c = container();
    await c.read(localeProvider.notifier).ready;
    c.read(localeProvider.notifier).locale = const Locale('en');
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(await LocaleStore(directory: dir).read(), 'en');
  });
}
