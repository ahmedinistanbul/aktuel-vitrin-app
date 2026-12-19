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
  final rows = [
    row(
      price: 299.9,
      oldPrice: 599.8,
      discount: 50,
      image: 'https://images.ceptesok.com/fixtures/01.jpg',
      unitPrice: {'value': 74.75, 'unit': 'L'},
    ),
    row(
      id: 'bim-2',
      store: 'bim',
      image: 'https://images.ceptesok.com/fixtures/02.jpg',
      category: 'dairy-breakfast',
      title: 'Süt Tam Yağlı 1 L',
      brand: 'PINAR',
      price: 32.5,
      oldPrice: 65,
      discount: 50,
    ),
    row(
      id: 'migros-3',
      store: 'migros',
      image: 'https://images.ceptesok.com/fixtures/03.jpg',
      title: 'Bulaşık Deterjanı Limon 750 ml',
      price: 89.9,
      oldPrice: 149.9,
      discount: 40,
    ),
    row(
      id: 'a101-4',
      store: 'a101',
      image: 'https://images.ceptesok.com/fixtures/04.jpg',
      category: 'snacks',
      title: 'Milka Sütlü Çikolata 100 g',
      brand: 'MILKA',
      price: 24.5,
      oldPrice: 49,
      discount: 50,
    ),
    row(
      id: 'sok-5',
      image: 'https://images.ceptesok.com/fixtures/05.jpg',
      category: 'drinks',
      title: 'Burn Enerji İçeceği 500 ml',
      price: 49.9,
      oldPrice: 100,
      discount: 50,
    ),
    row(
      id: 'carrefoursa-6',
      store: 'carrefoursa',
      image: 'https://images.ceptesok.com/fixtures/06.jpg',
      category: 'home-living',
      title: 'Piknik Sepeti 28 L',
      price: 149.5,
      oldPrice: 299,
      discount: 50,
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

/// The 32 real product photos shipped with the design system, used in place of
/// the network image a widget test cannot download.
///
/// They live under `test/fixtures/` rather than `assets/`: they are review and
/// golden fixtures, and bundling a megabyte of store photos into the shipped
/// app for that purpose would grow every install for nothing.
final List<String> _photoFiles = (Directory(
  'test/fixtures/products',
).listSync().whereType<File>().map((file) => file.path).toList()..sort());

ImageProvider _photo(String url) {
  final index = url.hashCode.abs() % _photoFiles.length;
  return MemoryImage(File(_photoFiles[index]).readAsBytesSync());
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
      await tester.pumpWidget(_wrap(const OfferDetailScreen(offerId: 'sok-1'), const Locale('ar')));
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
