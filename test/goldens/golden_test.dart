// ignore_for_file: public_member_api_docs
import 'dart:io';

import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/about/about_screen.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_screen.dart';
import 'package:aktuel_vitrin_app/ui/offer/offer_detail_screen.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_screen.dart';
import 'package:aktuel_vitrin_app/ui/search/search_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fixtures.dart';

final class _Repository implements OffersRepository {
  _Repository(this.snapshot);

  final OffersSnapshot snapshot;

  @override
  Future<Result<OffersSnapshot>> loadCached() async => Success<OffersSnapshot>(snapshot);

  @override
  Future<RefreshOutcome> refresh() async => RefreshUpdated(snapshot);
}

Future<void> _loadFonts() async {
  // Real glyphs, not Ahem boxes: goldens are only useful if the text is readable.
  for (final entry in {
    'NotoNaskhArabic': 'assets/fonts/NotoNaskhArabic-Regular.ttf',
    'NotoSans': 'test/fixtures/fonts/NotoSans-Regular.ttf',
    'Tajawal': 'assets/fonts/Tajawal-Regular.ttf',
    'NotoSansLatin': 'assets/fonts/NotoSansLatin-Subset.ttf',
  }.entries) {
    final bytes = File(entry.value).readAsBytesSync();
    final loader = FontLoader(entry.key)..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
  // Material icons live in the SDK, not in the app bundle, so a golden without
  // them renders every icon as an empty box.
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = root == null
      ? null
      : File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons != null && icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

OffersSnapshot _snapshot() {
  final rows = [
    row(price: 299.9, image: '', unitPrice: {'value': 74.75, 'unit': 'L'}),
    row(
      id: 'bim-2',
      store: 'bim',
      category: 'dairy-breakfast',
      title: 'Süt Tam Yağlı 1 L',
      brand: 'PINAR',
      price: 32.5,
      image: '',
    ),
    row(
      id: 'migros-3',
      store: 'migros',
      category: 'Temizlik Ürünleri',
      title: 'Bulaşık Deterjanı Limon 750 ml',
      price: 89.9,
      image: '',
    ),
  ];
  return snapshotWith(parseFixture(rows).offers);
}

Widget _wrap(Widget child, Locale locale) {
  final snapshot = _snapshot();
  return ProviderScope(
    overrides: [
      offersRepositoryProvider.overrideWithValue(_Repository(snapshot)),
      // A fixed clock: the fixture is dated 2026-12-19, so a real clock would
      // start showing the stale-data notice two days later and every golden
      // would fail from then on.
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 19, 13)),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // The real theme, with the bundled Latin face swapped in so glyphs render.
      theme: AppTheme.light(),
      home: child,
    ),
  );
}

void main() {
  // Goldens are generated and compared in UTC: the About screen prints the
  // catalog's timestamp in the device's local time, so a golden made in another
  // timezone differs from the one the runner produces. Regenerate with
  // `TZ=UTC flutter test --update-goldens`.
  setUpAll(_loadFonts);

  // The two widths the design is verified at.
  const sizes = [Size(360, 800), Size(390, 844)];
  for (final locale in [const Locale('ar'), const Locale('tr'), const Locale('en')]) {
    testWidgets('offers list golden ${locale.languageCode}', (tester) async {
      tester.view.physicalSize = sizes.first * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const OffersScreen(), locale));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(OffersScreen),
        matchesGoldenFile('images/offers_${locale.languageCode}_small.png'),
      );

      tester.view.physicalSize = sizes.last * 3;
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(OffersScreen),
        matchesGoldenFile('images/offers_${locale.languageCode}_large.png'),
      );
    });

    testWidgets('offer detail golden ${locale.languageCode}', (tester) async {
      tester.view.physicalSize = sizes.first * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const OfferDetailScreen(offerId: 'sok-1'), locale));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(OfferDetailScreen),
        matchesGoldenFile('images/detail_${locale.languageCode}_small.png'),
      );

      tester.view.physicalSize = sizes.last * 3;
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(OfferDetailScreen),
        matchesGoldenFile('images/detail_${locale.languageCode}_large.png'),
      );
    });

    testWidgets('search golden ${locale.languageCode}', (tester) async {
      tester.view.physicalSize = sizes.first * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const SearchScreen(), locale));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(SearchScreen),
        matchesGoldenFile('images/search_${locale.languageCode}_small.png'),
      );

      tester.view.physicalSize = sizes.last * 3;
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(SearchScreen),
        matchesGoldenFile('images/search_${locale.languageCode}_large.png'),
      );
    });

    testWidgets('saved list golden ${locale.languageCode}', (tester) async {
      tester.view.physicalSize = sizes.first * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const SavedListScreen(), locale));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(SavedListScreen),
        matchesGoldenFile('images/saved_${locale.languageCode}_small.png'),
      );

      tester.view.physicalSize = sizes.last * 3;
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(SavedListScreen),
        matchesGoldenFile('images/saved_${locale.languageCode}_large.png'),
      );
    });

    testWidgets('about golden ${locale.languageCode}', (tester) async {
      tester.view.physicalSize = sizes.first * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const AboutScreen(), locale));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(AboutScreen),
        matchesGoldenFile('images/about_${locale.languageCode}_small.png'),
      );

      tester.view.physicalSize = sizes.last * 3;
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(AboutScreen),
        matchesGoldenFile('images/about_${locale.languageCode}_large.png'),
      );
    });
  }
}
