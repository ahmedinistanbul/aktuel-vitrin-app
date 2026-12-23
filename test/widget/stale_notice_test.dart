// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_screen.dart';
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

/// The fixture is dated 2026-12-19 12:00 UTC.
final DateTime _fetchedAt = DateTime.utc(2026, 12, 19, 12);

Widget _wrap(OffersSnapshot snapshot, DateTime now) => ProviderScope(
  overrides: [
    offersRepositoryProvider.overrideWithValue(_Repository(snapshot)),
    clockProvider.overrideWithValue(() => now),
  ],
  child: const MaterialApp(
    locale: Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: OffersScreen(),
  ),
);

void main() {
  // The stale notice is driven by the injected clock, not DateTime.now(). If it
  // went back to the wall clock, the goldens would start failing two days after
  // they were made, which is exactly what happened on 2026-12-21.
  testWidgets('a snapshot under 48 hours old shows no notice', (tester) async {
    final snapshot = snapshotWith(parseFixture([row(image: '')]).offers, fetchedAt: _fetchedAt);
    await tester.pumpWidget(_wrap(snapshot, _fetchedAt.add(const Duration(hours: 47))));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.schedule), findsNothing);
    expect(find.textContaining('stale'), findsNothing);
  });

  testWidgets('a snapshot over 48 hours old says so', (tester) async {
    final snapshot = snapshotWith(parseFixture([row(image: '')]).offers, fetchedAt: _fetchedAt);
    await tester.pumpWidget(_wrap(snapshot, _fetchedAt.add(const Duration(hours: 49))));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.schedule), findsOneWidget);
  });
}
