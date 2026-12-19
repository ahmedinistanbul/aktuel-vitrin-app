import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Drives the offers list: cached catalog first, then a network refresh.
final class OffersController extends Notifier<OffersState> {
  int _generation = 0;

  @override
  OffersState build() {
    Future<void>.microtask(_start);
    return const OffersLoading();
  }

  Future<void> _start() async {
    final repository = ref.read(offersRepositoryProvider);
    final cached = await repository.loadCached();
    final cachedSnapshot = cached.valueOrNull;
    if (cachedSnapshot != null) {
      state = _readyFrom(cachedSnapshot, refreshing: true);
    }
    await _refresh();
  }

  /// Forces a network refresh, keeping the current list on screen.
  Future<void> refresh() async {
    if (state is OffersReady) {
      state = _readyFrom(
        OffersSnapshot(
          offers: (state as OffersReady).offers,
          fetchedAt: (state as OffersReady).fetchedAt,
          fromCache: (state as OffersReady).fromCache,
          searchIndex: (state as OffersReady).searchIndex,
        ),
        refreshing: true,
      );
    }
    await _refresh();
  }

  Future<void> _refresh() async {
    final repository = ref.read(offersRepositoryProvider);
    final generation = ++_generation;
    final outcome = await repository.refresh();
    if (generation != _generation) return;
    switch (outcome) {
      case RefreshUpdated(:final snapshot):
        state = _readyFrom(snapshot);
      case RefreshNotModified():
        final current = state;
        if (current is OffersReady) {
          state = OffersReady(
            offers: current.offers,
            searchIndex: current.searchIndex,
            searchIndexById: current.searchIndexById,
            fetchedAt: current.fetchedAt,
            fromCache: false,
          );
        }
      case RefreshFailed(:final failure):
        final current = state;
        if (current is OffersReady) {
          state = OffersReady(
            offers: current.offers,
            searchIndex: current.searchIndex,
            searchIndexById: current.searchIndexById,
            fetchedAt: current.fetchedAt,
            fromCache: current.fromCache,
          );
        } else {
          state = OffersFailed(failure);
        }
    }
  }

  OffersReady _readyFrom(OffersSnapshot snapshot, {bool refreshing = false}) {
    return OffersReady(
      offers: snapshot.offers,
      searchIndex: snapshot.searchIndex,
      searchIndexById: {
        for (var i = 0; i < snapshot.offers.length; i++)
          snapshot.offers[i].id: snapshot.searchIndex[i],
      },
      fetchedAt: snapshot.fetchedAt,
      fromCache: snapshot.fromCache,
      refreshing: refreshing,
    );
  }
}

/// The offers list controller.
final offersControllerProvider = NotifierProvider<OffersController, OffersState>(
  OffersController.new,
);

/// The current search text, debounced by the search field.
final class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  /// The current query text.
  String get query => state;

  /// The current query text.
  set query(String value) => state = value;
}

/// Holds the active search query.
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);
