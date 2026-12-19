// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_controller.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_saved_list.dart';
import '../helpers/fixtures.dart';

final class _Repository implements OffersRepository {
  _Repository(this.snapshot);

  final OffersSnapshot snapshot;

  @override
  Future<Result<OffersSnapshot>> loadCached() async => Success<OffersSnapshot>(snapshot);

  @override
  Future<RefreshOutcome> refresh() async => RefreshUpdated(snapshot);
}

void main() {
  testWidgets('lists the saved offers with their quantities', (tester) async {
    final snapshot = snapshotWith(parseFixture([
      row(price: 100, image: ''),
      row(id: 'bim-2', store: 'bim', title: 'Süt', price: 40, image: ''),
    ]).offers);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          offersRepositoryProvider.overrideWithValue(_Repository(snapshot)),
          savedListProvider.overrideWith(
            () => FakeSavedListNotifier(const [
              SavedItem(offerId: 'sok-1', quantity: 2),
              SavedItem(offerId: 'bim-2'),
            ]),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SavedListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My list'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Süt'), findsOneWidget);
  });

  testWidgets('says the list is empty when it is', (tester) async {
    final snapshot = snapshotWith(parseFixture([row(image: '')]).offers);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          offersRepositoryProvider.overrideWithValue(_Repository(snapshot)),
          savedListProvider.overrideWith(
            () => FakeSavedListNotifier(const []),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SavedListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Your list is empty'), findsOneWidget);
  });
}
