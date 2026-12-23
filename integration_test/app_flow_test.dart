// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/app/app.dart';
import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/data/models/snapshot_parser.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

final class _Repository implements OffersRepository {
  _Repository(this.snapshot);

  final OffersSnapshot snapshot;

  @override
  Future<Result<OffersSnapshot>> loadCached() async => Success<OffersSnapshot>(snapshot);

  @override
  Future<RefreshOutcome> refresh() async => RefreshUpdated(snapshot);
}

/// A flow test that runs on a real device or emulator: open → list → search →
/// product. It pumps the real app widget, router included: an earlier version
/// wrapped OffersScreen in a bare MaterialApp, so tapping a card threw "No
/// GoRouter found in context" and the test could never pass. The language switch
/// is covered by test/widget/locale_choice_test.dart instead.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const raw = '''
[
 {"id":"sok-1","title":"Peros Sıvı Bakım Deterjanı 4 L","brand":"PEROS","store":"sok","category":"cleaning","price":299.9,"image":""},
 {"id":"bim-2","title":"Süt Tam Yağlı 1 L","brand":"PINAR","store":"bim","category":"dairy-breakfast","price":32.5,"image":""},
 {"id":"migros-3","title":"Ekmek Tam Buğday","brand":"UNO","store":"migros","category":"bakery","price":24.0,"image":""}
]''';
  final snapshot = parseSnapshot(raw, DateTime.now().toUtc(), fromCache: false);

  testWidgets('open, search, open a product', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          offersRepositoryProvider.overrideWithValue(_Repository(snapshot)),
          // A fixed language, so the run does not depend on what the device stored.
          initialLocaleProvider.overrideWithValue(const Locale('tr')),
        ],
        child: const AktuelVitrinApp(),
      ),
    );
    await tester.pumpAndSettle();

    // List
    expect(find.text('Süt Tam Yağlı 1 L'), findsOneWidget);

    // Search
    await tester.enterText(find.byType(TextField), 'ekmek');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.text('Ekmek Tam Buğday'), findsOneWidget);
    expect(find.text('Süt Tam Yağlı 1 L'), findsNothing);

    // Product. The detail screen shows the title, the store and a share action;
    // it does not show the brand, so asserting on "UNO" could never pass.
    await tester.tap(find.text('Ekmek Tam Buğday'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.ios_share), findsOneWidget, reason: 'the detail screen opened');
    expect(find.text('Ekmek Tam Buğday'), findsOneWidget);
    expect(find.textContaining('24'), findsWidgets);
  });
}
