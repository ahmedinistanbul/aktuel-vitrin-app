// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/offer/offer_detail_screen.dart';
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

Widget _wrap(OffersSnapshot snapshot, String id) {
  return ProviderScope(
    overrides: [offersRepositoryProvider.overrideWithValue(_Repository(snapshot))],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: OfferDetailScreen(offerId: id),
    ),
  );
}

void main() {
  final offer = parseFixture([row(id: 'sok-653255', title: 'Peros Sıvı Bakım Deterjanı')])
      .offers
      .single;
  final snapshot = snapshotWith([offer]);

  testWidgets('shows the product, its store and its price', (tester) async {
    await tester.pumpWidget(_wrap(snapshot, 'sok-653255'));
    await tester.pumpAndSettle();

    expect(find.text('Peros Sıvı Bakım Deterjanı'), findsOneWidget);
    // Prices go through intl for the active locale, and the run is wrapped in a
    // bidi isolate so it keeps its order inside an RTL sentence.
    expect(find.textContaining('299.00'), findsOneWidget);
    expect(find.text('Şok'), findsWidgets);
  });

  testWidgets('says the offer is gone when the id is unknown', (tester) async {
    await tester.pumpWidget(_wrap(snapshot, 'not-a-real-id'));
    await tester.pumpAndSettle();

    expect(find.text('This offer is no longer available'), findsOneWidget);
  });
}
