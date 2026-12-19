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
      image: 'https://images.ceptesok.com/fixtures/sok.jpg',
      unitPrice: {'value': 74.75, 'unit': 'L'},
    ),
    row(
      id: 'bim-2',
      store: 'bim',
      image: 'https://images.ceptesok.com/fixtures/bim.jpg',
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
      image: 'https://images.ceptesok.com/fixtures/bizimtoptan.jpg',
      title: 'Bulaşık Deterjanı Limon 750 ml',
      price: 89.9,
      oldPrice: 149.9,
      discount: 40,
    ),
    row(
      id: 'a101-4',
      store: 'a101',
      image: 'https://images.ceptesok.com/fixtures/gratis.jpg',
      category: 'snacks',
      title: 'Milka Sütlü Çikolata 100 g',
      brand: 'MILKA',
      price: 24.5,
      oldPrice: 49,
      discount: 50,
    ),
    row(
      id: 'sok-5',
      image: 'https://images.ceptesok.com/fixtures/hakmarexpress.jpg',
      category: 'drinks',
      title: 'Burn Enerji İçeceği 500 ml',
      price: 49.9,
      oldPrice: 100,
      discount: 50,
    ),
    row(
      id: 'carrefoursa-6',
      store: 'carrefoursa',
      image: 'https://images.ceptesok.com/fixtures/happy.jpg',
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

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

/// Real product photos, resized for the repo, keyed by store slug.
ImageProvider _photo(String url) {
  final store = url.split('/').last.replaceAll('.jpg', '');
  final file = File('test/fixtures/images/$store.jpg');
  return MemoryImage(file.readAsBytesSync());
}

void main() {
  setUpAll(_loadFonts);

  setUp(() {
    SafeProductImage.debugImageOverride = _photo;
  });

  tearDown(() {
    SafeProductImage.debugImageOverride = null;
  });

  testWidgets('home ar', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_wrap(const OffersScreen(), const Locale('ar')));
    await tester.pumpAndSettle();
    await _settleImages(tester);
    await expectLater(find.byType(OffersScreen), matchesGoldenFile('images/home_ar.png'));
  });

  testWidgets('home ar 360dp', (tester) async {
    // The smallest phone width the app supports: the title must not truncate.
    tester.view.physicalSize = const Size(360, 800) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(const OffersScreen(), const Locale('ar')));
    await tester.pumpAndSettle();
    await _settleImages(tester);
    expect(find.text('أكتويل فيترين'), findsOneWidget);
    await expectLater(find.byType(OffersScreen), matchesGoldenFile('images/home_ar_360.png'));
  });

  testWidgets('home en', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_wrap(const OffersScreen(), const Locale('en')));
    await tester.pumpAndSettle();
    await _settleImages(tester);
    await expectLater(find.byType(OffersScreen), matchesGoldenFile('images/home_en.png'));
  });

  testWidgets('filters ar', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_wrap(const OffersScreen(), const Locale('ar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.tune).first);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('images/filters_ar.png'));
  });

  testWidgets('my list ar', (tester) async {
    _phone(tester);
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
    await _settleImages(tester);
    await expectLater(find.byType(SavedListScreen), matchesGoldenFile('images/list_ar.png'));
  });

  testWidgets('search ar', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_wrap(const SearchScreen(), const Locale('ar')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'süt');
    await tester.pumpAndSettle();
    await _settleImages(tester);
    await expectLater(find.byType(SearchScreen), matchesGoldenFile('images/search_ar.png'));
  });

  testWidgets('product ar', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_wrap(const OfferDetailScreen(offerId: 'sok-1'), const Locale('ar')));
    await tester.pumpAndSettle();
    await _settleImages(tester);
    await expectLater(find.byType(OfferDetailScreen), matchesGoldenFile('images/product_ar.png'));
  });
}
