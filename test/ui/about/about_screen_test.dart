// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/about/about_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fixtures.dart';

final class _Repository implements OffersRepository {
  _Repository(this.snapshot);

  final OffersSnapshot snapshot;

  @override
  Future<Result<OffersSnapshot>> loadCached() async => Success<OffersSnapshot>(snapshot);

  @override
  Future<RefreshOutcome> refresh() async => RefreshUpdated(snapshot);
}

Widget _wrap(OffersSnapshot snapshot, Locale locale) {
  return ProviderScope(
    overrides: [offersRepositoryProvider.overrideWithValue(_Repository(snapshot))],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AboutScreen(),
    ),
  );
}

void main() {
  final offers = parseFixture([
    row(id: 'sok-1', title: 'Süt', store: 'Şok'),
    row(id: 'bim-2', title: 'Ekmek', store: 'BİM'),
    row(id: 'bim-3', title: 'Yoğurt', store: 'BİM'),
  ]).offers;
  final snapshot = snapshotWith(offers);

  testWidgets('names the build, the source and the cache format', (tester) async {
    await tester.pumpWidget(_wrap(snapshot, const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Aktuel Vitrin'), findsOneWidget);
    expect(find.text('App version ${AppInfo.version}'), findsOneWidget);
    expect(find.text('Data source'), findsOneWidget);
    expect(find.textContaining('page.json'), findsOneWidget);
    expect(find.text('Cache format v1'), findsOneWidget);
  });

  testWidgets('counts the distinct stores, not the offers', (tester) async {
    await tester.pumpWidget(_wrap(snapshot, const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('2 stores'), findsOneWidget);
    expect(find.text('3 offers'), findsOneWidget);
  });

  testWidgets('is translated', (tester) async {
    await tester.pumpWidget(_wrap(snapshot, const Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text('حول التطبيق'), findsOneWidget);
    expect(find.text('2 سلسلة'), findsOneWidget);
  });
}
