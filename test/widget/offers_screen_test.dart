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

final class _FakeRepository implements OffersRepository {
  _FakeRepository({required this.snapshot, this.failRefresh = false});

  final OffersSnapshot? snapshot;
  final bool failRefresh;

  @override
  Future<Result<OffersSnapshot>> loadCached() async {
    final value = snapshot;
    return value == null
        ? const Failure<OffersSnapshot>(NoDataFailure())
        : Success<OffersSnapshot>(value);
  }

  @override
  Future<RefreshOutcome> refresh() async {
    if (failRefresh) return const RefreshFailed(NetworkFailure());
    final value = snapshot;
    if (value == null) return const RefreshFailed(NoDataFailure());
    return RefreshUpdated(value);
  }
}

Widget _wrap(OffersRepository repository, {Locale locale = const Locale('en')}) {
  return ProviderScope(
    overrides: [offersRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const OffersScreen(),
    ),
  );
}

void main() {
  testWidgets('shows offers from the repository', (tester) async {
    final snapshot = snapshotWith([
      parseFixture([row(id: 'a-1', title: 'Süt 1 L')]).offers.single,
      parseFixture([row(id: 'b-2', title: 'Ekmek Tam Buğday', store: 'bim')]).offers.single,
    ]);
    await tester.pumpWidget(_wrap(_FakeRepository(snapshot: snapshot)));
    await tester.pumpAndSettle();

    expect(find.text('Süt 1 L'), findsOneWidget);
    expect(find.text('Ekmek Tam Buğday'), findsOneWidget);
    expect(find.textContaining('2'), findsWidgets);
  });

  testWidgets('filters as the user types', (tester) async {
    final snapshot = snapshotWith([
      parseFixture([row(id: 'a-1', title: 'Süt 1 L')]).offers.single,
      parseFixture([row(id: 'b-2', title: 'Ekmek Tam Buğday', store: 'bim')]).offers.single,
    ]);
    await tester.pumpWidget(_wrap(_FakeRepository(snapshot: snapshot)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ekmek');
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('Ekmek Tam Buğday'), findsOneWidget);
    expect(find.text('Süt 1 L'), findsNothing);
  });

  testWidgets('offers a retry when the catalog cannot be loaded', (tester) async {
    await tester.pumpWidget(_wrap(_FakeRepository(snapshot: null, failRefresh: true)));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('survives 200% text scaling without clipping', (tester) async {
    final snapshot = snapshotWith([
      parseFixture([row(id: 'a-1')]).offers.single,
    ]);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: _wrap(_FakeRepository(snapshot: snapshot)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Peros Sıvı Bakım Deterjanı Renkliler 4 L'), findsOneWidget);
  });

  testWidgets('renders right to left in Arabic', (tester) async {
    final snapshot = snapshotWith([
      parseFixture([row(id: 'a-1', title: 'Süt 1 L')]).offers.single,
    ]);
    await tester.pumpWidget(_wrap(_FakeRepository(snapshot: snapshot), locale: const Locale('ar')));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byType(TextField))), TextDirection.rtl);
  });
}
