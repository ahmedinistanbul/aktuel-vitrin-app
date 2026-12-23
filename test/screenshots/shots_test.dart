import 'dart:convert';
import 'dart:io';

import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_controller.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_screen.dart';
import 'package:aktuel_vitrin_app/ui/offer/offer_detail_screen.dart';
import 'package:aktuel_vitrin_app/ui/offers/filter_sheet.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_screen.dart';
import 'package:aktuel_vitrin_app/ui/search/search_screen.dart';
import 'package:aktuel_vitrin_app/ui/shared/safe_product_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_saved_list.dart';
import '../helpers/fixtures.dart';

// ignore_for_file: public_member_api_docs
// Renders the review screenshots at the phone width the design is drawn for.
// Run with: flutter test --update-goldens test/screenshots

final class _Repository implements OffersRepository {
  _Repository(this.snapshot);

  final OffersSnapshot snapshot;

  @override
  Future<Result<OffersSnapshot>> loadCached() async => Success<OffersSnapshot>(snapshot);

  @override
  Future<RefreshOutcome> refresh() async => RefreshUpdated(snapshot);
}

Future<void> _loadFonts() async {
  for (final entry in {
    'Tajawal': 'assets/fonts/Tajawal-Regular.ttf',
    'NotoSansLatin': 'assets/fonts/NotoSansLatin-Subset.ttf',
    'NotoNaskhArabic': 'assets/fonts/NotoNaskhArabic-Regular.ttf',
  }.entries) {
    final bytes = File(entry.value).readAsBytesSync();
    final loader = FontLoader(entry.key)..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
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
  // Real catalog rows, copied from https://aktuel-vitrin.pages.dev/data/page.json:
  // real title, store, category, price and the offer's own photo. A review
  // screenshot whose picture does not match its name is worse than no picture.
  final rows = [
    row(
      id: 'sok-867144',
      category: 'supplements',
      title: 'Bahs. Whey Protein Tozu 406 g',
      brand: '',
      price: 899,
      oldPrice: 1299,
      discount: 31,
      image: 'https://images.ceptesok.com/cdn-cgi/image/width=216,height=216,fit=pad,quality=80,format=webp/product-assets/sub-folder/7ba41ca0-2ad3-4870-ac26-0bbf5d5a1012.png',
      unitPrice: {'value': 221.43, 'unit': '100g'},
    ),
    row(
      id: 'a101-17003609',
      store: 'a101',
      category: 'snacks',
      title: 'Luppo Sandviç Kek 24x25 G',
      brand: 'Luppo',
      price: 180,
      oldPrice: 280,
      discount: 36,
      image: 'https://cdn2.a101.com.tr/dbmk89vnr/CALL/Image/get/TB8-7jlz6o_3840x3840.png',
      unitPrice: {'value': 30, 'unit': '100g'},
    ),
    row(
      id: 'bim-74219',
      store: 'bim',
      title: 'Asperox Sarı Güç Sprey',
      brand: 'Asperox',
      price: 99,
      oldPrice: 159,
      discount: 38,
      image: 'https://cdn1.bim.com.tr/uploads/aktuel-urunler/1730_kucuk_543X467_6845_01-31_aralik_i-ndi-ri-m_0006_vector-smart-object.jpg',
      unitPrice: {'value': 99, 'unit': 'L'},
    ),
    row(
      id: 'migros-08044606',
      store: 'migros',
      category: 'drinks',
      title: 'Sultan Dumbbell Su 1.5 L',
      brand: 'Sultan',
      price: 49.5,
      oldPrice: 79.9,
      discount: 38,
      image: 'https://images.migrosone.com/sanalmarket/product/08044606/08044606_1-712ea8.jpg',
      unitPrice: {'value': 33, 'unit': 'L'},
    ),
    row(
      id: 'carrefoursa-30037500',
      store: 'carrefoursa',
      category: 'pantry',
      title: 'Yudum Egemden Sızma Zeytinyağı Yumuşak Lezzet 1 L',
      brand: 'Yudum',
      price: 274.95,
      oldPrice: 524.95,
      discount: 48,
      image: 'https://images.csfour.com/mnresize/120/120/productimage/30037500/30037500_0_MC/8796520841266_1666616406937.jpg',
      unitPrice: {'value': 274.95, 'unit': 'L'},
    ),
  ];
  return snapshotWith(parseFixture(rows).offers);
}

Widget _wrap(Widget child, Locale locale, {List<SavedItem> saved = const []}) {
  final snapshot = _snapshot();
  return ProviderScope(
    overrides: [
      offersRepositoryProvider.overrideWithValue(_Repository(snapshot)),
      savedListProvider.overrideWith(() => FakeSavedListNotifier(saved)),
      // Fixed clock, so the stale-data notice does not appear as the fixture ages.
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 19, 13)),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: child,
    ),
  );
}

/// Lets the in-memory product photos decode before the frame is captured.
Future<void> _settleImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

/// The offer's own photo, saved from the live catalog under `test/fixtures/products/`.
///
/// `manifest.json` maps the catalog image URL to the downloaded file, so every
/// card shows the picture of the product it names. They live under
/// `test/fixtures/` rather than `assets/`: they are review and golden fixtures,
/// and store photos do not belong in the shipped binary.
final Map<String, String> _photoManifest = (jsonDecode(
  File('test/fixtures/products/manifest.json').readAsStringSync(),
) as Map<String, Object?>).map((key, value) => MapEntry(key, value! as String));

ImageProvider _photo(String url) {
  final name = _photoManifest[url];
  if (name != null) {
    return MemoryImage(File('test/fixtures/products/$name').readAsBytesSync());
  }
  return MemoryImage(
    File('test/fixtures/products/${_photoManifest.values.first}').readAsBytesSync(),
  );
}

void main() {
  setUpAll(_loadFonts);

  setUp(() {
    SafeProductImage.debugImageOverride = _photo;
  });

  tearDown(() {
    SafeProductImage.debugImageOverride = null;
  });

  // The design is verified at both widths the spec names, smallest first.
  for (final width in const [360.0, 390.0]) {
    final size = width == 360 ? const Size(360, 800) : const Size(390, 844);
    final tag = width.toInt();

    void phone(WidgetTester tester) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('home ar $tag', (tester) async {
      phone(tester);
      await tester.pumpWidget(_wrap(const OffersScreen(), const Locale('ar')));
      await tester.pumpAndSettle();
      await _settleImages(tester);
      expect(find.text('أكتويل فيترين'), findsOneWidget);
      await expectLater(find.byType(OffersScreen), matchesGoldenFile('images/home_ar_$tag.png'));
    });

    testWidgets('home en $tag', (tester) async {
      phone(tester);
      await tester.pumpWidget(_wrap(const OffersScreen(), const Locale('en')));
      await tester.pumpAndSettle();
      await _settleImages(tester);
      await expectLater(find.byType(OffersScreen), matchesGoldenFile('images/home_en_$tag.png'));
    });

    testWidgets('filters ar $tag', (tester) async {
      phone(tester);
      await tester.pumpWidget(_wrap(const OffersScreen(), const Locale('ar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.tune).first);
      await tester.pumpAndSettle();
      // The sheet itself, not the whole app: the review is of the filter panel.
      await expectLater(find.byType(FilterSheet), matchesGoldenFile('images/filters_ar_$tag.png'));
    });

    testWidgets('product ar $tag', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        _wrap(const OfferDetailScreen(offerId: 'sok-867144'), const Locale('ar')),
      );
      await tester.pumpAndSettle();
      await _settleImages(tester);
      await expectLater(
        find.byType(OfferDetailScreen),
        matchesGoldenFile('images/product_ar_$tag.png'),
      );
    });

    testWidgets('search ar $tag', (tester) async {
      phone(tester);
      await tester.pumpWidget(_wrap(const SearchScreen(), const Locale('ar')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'süt');
      await tester.pumpAndSettle();
      await _settleImages(tester);
      await expectLater(find.byType(SearchScreen), matchesGoldenFile('images/search_ar_$tag.png'));
    });

    testWidgets('my list ar $tag', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        _wrap(
          const SavedListScreen(),
          const Locale('ar'),
          saved: const [
            SavedItem(offerId: 'sok-1', quantity: 2),
            SavedItem(offerId: 'bim-2'),
            SavedItem(offerId: 'migros-3'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _settleImages(tester);
      await expectLater(find.byType(SavedListScreen), matchesGoldenFile('images/list_ar_$tag.png'));
    });
  }
}
