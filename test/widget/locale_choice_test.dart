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

  ProviderContainer container({Locale? initial}) {
    final c = ProviderContainer(
      overrides: [
        localeStoreProvider.overrideWithValue(LocaleStore(directory: dir)),
        initialLocaleProvider.overrideWithValue(initial),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('opens in Arabic when nothing was read at launch', () {
    expect(container().read(localeProvider), const Locale('ar'));
  });

  test('uses the language main() read before the first frame', () {
    expect(container(initial: const Locale('tr')).read(localeProvider), const Locale('tr'));
  });

  test('keeps a new choice on the device', () async {
    final c = container();
    c.read(localeProvider.notifier).locale = const Locale('en');
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(await LocaleStore(directory: dir).read(), 'en');
  });

  test('a closed provider does not throw when the write finishes', () async {
    final c = container();
    c.read(localeProvider.notifier).locale = const Locale('en');
    c.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(await LocaleStore(directory: dir).read(), 'en');
  });
}
