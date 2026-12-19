// ignore_for_file: public_member_api_docs
import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';

final class _Repository implements OffersRepository {
  _Repository({this.cached, this.outcome});

  final OffersSnapshot? cached;
  final RefreshOutcome? outcome;
  int refreshCalls = 0;

  @override
  Future<Result<OffersSnapshot>> loadCached() async {
    final value = cached;
    return value == null
        ? const Failure<OffersSnapshot>(NoDataFailure())
        : Success<OffersSnapshot>(value);
  }

  @override
  Future<RefreshOutcome> refresh() async {
    refreshCalls++;
    return outcome ?? const RefreshFailed(NetworkFailure());
  }
}

ProviderContainer _container(OffersRepository repository) {
  final container = ProviderContainer(
    overrides: [offersRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final snapshot = snapshotWith([
    parseFixture([row(id: 'a-1')]).offers.single,
    parseFixture([row(id: 'b-2', store: 'bim')]).offers.single,
  ], fromCache: true);

  test('shows the cached catalog, then swaps in the fresh one', () async {
    final repository = _Repository(cached: snapshot, outcome: RefreshUpdated(snapshot));
    final container = _container(repository);
    final states = <OffersState>[];
    container.listen(
      offersControllerProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );

    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(states.first, isA<OffersLoading>());
    expect(states.last, isA<OffersReady>());
    expect((states.last as OffersReady).offers.length, 2);
    expect(repository.refreshCalls, 1);
  });

  test('keeps the cached list when the refresh fails', () async {
    final repository = _Repository(cached: snapshot);
    final container = _container(repository)
      ..listen(offersControllerProvider, (_, __) {}, fireImmediately: true);

    await Future<void>.delayed(const Duration(milliseconds: 50));

    final state = container.read(offersControllerProvider);
    expect(state, isA<OffersReady>());
    expect((state as OffersReady).refreshing, isFalse);
  });

  test('fails when there is no cache and the network fails', () async {
    final repository = _Repository();
    final container = _container(repository)
      ..listen(offersControllerProvider, (_, __) {}, fireImmediately: true);

    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(container.read(offersControllerProvider), isA<OffersFailed>());
  });

  test('a 304 keeps the catalog and drops the cache banner', () async {
    final repository = _Repository(
      cached: snapshot,
      outcome: RefreshNotModified(DateTime.utc(2026, 12, 19, 13)),
    );
    final container = _container(repository)
      ..listen(offersControllerProvider, (_, __) {}, fireImmediately: true);

    await Future<void>.delayed(const Duration(milliseconds: 50));

    final state = container.read(offersControllerProvider) as OffersReady;
    expect(state.fromCache, isFalse);
    expect(state.offers.length, 2);
  });
}
