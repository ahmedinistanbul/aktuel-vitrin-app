import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_controller.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_screen.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_screen.dart';
import 'package:aktuel_vitrin_app/ui/search/search_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_saved_list.dart';
import '../helpers/fixtures.dart';

/// Every icon button has to say what it does.
///
/// An icon-only button that carries no tooltip and no semantic label is
/// announced as "button" and nothing else, which leaves a screen-reader user
/// with no idea what it will do. This test walks every screen's widget tree and
/// fails on the first one that says nothing.
final _rows = [
  row(title: 'Süt 1 L', price: 32.5, oldPrice: 65, discount: 50),
  row(
    id: 'a101-2',
    store: 'a101',
    title: 'Çikolata 100 g',
    price: 24.5,
    oldPrice: 49,
    discount: 50,
  ),
];

final class _Repository implements OffersRepository {
  _Repository(this.snapshot);

  final OffersSnapshot snapshot;

  @override
  Future<Result<OffersSnapshot>> loadCached() async => Success<OffersSnapshot>(snapshot);

  @override
  Future<RefreshOutcome> refresh() async => RefreshUpdated(snapshot);
}

void main() {
  final screens = <String, Widget>{
    'offers': const OffersScreen(),
    'search': const SearchScreen(),
    // Seeded so the quantity stepper is on screen: an empty list has no
    // icon buttons to check.
    'saved list': const SavedListScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key}: every icon button is labelled', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            offersRepositoryProvider.overrideWithValue(_Repository(parseFixture(_rows))),
            savedListProvider.overrideWith(
              () => FakeSavedListNotifier([const SavedItem(offerId: 'sok-1', quantity: 2)]),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light(),
            home: entry.value,
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (entry.key == 'search') {
        await tester.enterText(find.byType(TextField), 'süt');
        await tester.pumpAndSettle();
      }

      final buttons = tester.widgetList<IconButton>(find.byType(IconButton)).toList();
      expect(buttons, isNotEmpty, reason: 'the ${entry.key} screen shows no icon button to check');

      final unlabelled = <String>[];
      for (final button in buttons) {
        final tooltip = button.tooltip?.trim() ?? '';
        if (tooltip.isEmpty) {
          unlabelled.add('${button.icon.runtimeType}');
        }
      }
      expect(unlabelled, isEmpty, reason: '${entry.key} has icon buttons with no tooltip or label');
    });
  }
}
