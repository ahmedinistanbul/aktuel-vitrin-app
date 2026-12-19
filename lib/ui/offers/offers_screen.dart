import 'dart:async';

import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/app/router.dart';
import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/usecases/filter_offers.dart';
import 'package:aktuel_vitrin_app/domain/usecases/search_offers.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/filter_provider.dart';
import 'package:aktuel_vitrin_app/ui/offers/filter_sheet.dart';
import 'package:aktuel_vitrin_app/ui/offers/offer_card.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The offers list: search, filters, catalog, refresh and language switch.
final class OffersScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const OffersScreen({super.key});

  @override
  ConsumerState<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends ConsumerState<OffersScreen> {
  static const List<(String, String)> _languages = [
    ('ar', 'العربية'),
    ('tr', 'Türkçe'),
    ('en', 'English'),
    ('fa', 'فارسی'),
    ('ur', 'اردو'),
    ('ru', 'Русский'),
    ('de', 'Deutsch'),
    ('fr', 'Français'),
    ('es', 'Español'),
  ];

  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      ref.read(searchQueryProvider.notifier).query = value;
    });
  }

  Future<void> _openFilters(List<Offer> offers, String languageCode) async {
    final current = ref.read(offerFilterProvider);
    final picked = await showModalBottomSheet<OfferFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.page,
      builder: (context) => FilterSheet(
        filter: current,
        offers: offers,
        languageCode: languageCode,
      ),
    );
    if (picked != null) {
      ref.read(offerFilterProvider.notifier).apply(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(offersControllerProvider);
    final locale = Localizations.localeOf(context);
    final languageCode = locale.languageCode;
    final offers = state is OffersReady ? state.offers : const <Offer>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: l10n.searchHint,
            onPressed: () => context.push(Routes.search),
          ),
          _BasketAction(
            onTap: () => context.push(Routes.savedList),
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: l10n.filters,
            onPressed: offers.isEmpty ? null : () => _openFilters(offers, languageCode),
          ),
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            tooltip: l10n.language,
            onSelected: (locale) => ref.read(localeProvider.notifier).locale = locale,
            itemBuilder: (context) => [
              for (final (code, label) in _languages)
                PopupMenuItem<Locale>(value: Locale(code), child: Text(label)),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.about,
            onSelected: (value) {
              if (value == 'refresh') {
                ref.read(offersControllerProvider.notifier).refresh();
              } else {
                context.push(Routes.about);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(value: 'refresh', child: Text(l10n.retry)),
              PopupMenuItem<String>(value: 'about', child: Text(l10n.about)),
            ],
          ),
        ],
      ),
      body: switch (state) {
        OffersLoading() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: Insets.md),
              Text(l10n.loading),
            ],
          ),
        ),
        OffersFailed(:final failure) => _FailureView(failure: failure),
        OffersReady ready => _ReadyView(
          state: ready,
          controller: _controller,
          onQueryChanged: _onQueryChanged,
          languageCode: languageCode,
          onOpenFilters: () => _openFilters(ready.offers, languageCode),
        ),
      },
    );
  }
}

class _BasketAction extends ConsumerWidget {
  const _BasketAction({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(savedListProvider).valueOrNull ?? const [];
    final units = saved.fold<int>(0, (sum, item) => sum + item.quantity);
    return IconButton(
      tooltip: l10n.myList,
      onPressed: onTap,
      icon: Badge(
        isLabelVisible: units > 0,
        label: Text('$units'),
        backgroundColor: AppTheme.brandLime,
        textColor: AppTheme.brandGreen,
        child: const Icon(Icons.shopping_basket_outlined),
      ),
    );
  }
}

class _ReadyView extends ConsumerWidget {
  const _ReadyView({
    required this.state,
    required this.controller,
    required this.onQueryChanged,
    required this.languageCode,
    required this.onOpenFilters,
  });

  final OffersReady state;
  final TextEditingController controller;
  final ValueChanged<String> onQueryChanged;
  final String languageCode;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final query = ref.watch(searchQueryProvider);
    final filter = ref.watch(offerFilterProvider);
    final filtered = filter.apply(state.offers);
    final visible = SearchOffers.call(
      offers: filtered,
      searchIndex: _indexFor(state, filtered),
      query: query,
    );
    final stale = DateTime.now().toUtc().difference(state.fetchedAt) > const Duration(hours: 48);
    return Column(
      children: [
        if (state.fromCache || stale)
          _Notice(
            text: stale ? l10n.staleData : l10n.showingCached,
            icon: stale ? Icons.schedule : Icons.cloud_off,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.sm),
          child: TextField(
            controller: controller,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        controller.clear();
                        onQueryChanged('');
                      },
                    ),
            ),
          ),
        ),
        _FilterStrip(
          filter: filter,
          onOpenFilters: onOpenFilters,
          onSort: (sort) => ref.read(offerFilterProvider.notifier).setSort(sort),
          onClearStore: () => ref.read(offerFilterProvider.notifier).toggleStore(filter.store),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xs, Insets.lg, Insets.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.offersCount(visible.length),
                  style: theme.textTheme.labelLarge?.copyWith(color: AppTheme.muted),
                ),
              ),
              if (state.refreshing)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(Insets.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off, size: 40, color: AppTheme.muted),
                        const SizedBox(height: Insets.sm),
                        Text(l10n.noResults, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                )
              : GridView.builder(
                  key: const PageStorageKey<String>('offers'),
                  padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xs, Insets.lg, Insets.xl),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: Insets.md,
                    crossAxisSpacing: Insets.md,
                    childAspectRatio: 0.62,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final offer = visible[index];
                    return OfferCard(
                      offer: offer,
                      languageCode: languageCode,
                      animationIndex: index,
                      onTap: () => context.push('/offer/${offer.id}'),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// The search haystacks that line up with the filtered list.
  ///
  /// Filtering reorders and drops rows, so the parallel index built for the whole
  /// catalog cannot be used as-is; the ids keep the two lists aligned.
  List<String> _indexFor(OffersReady state, List<Offer> filtered) {
    final byId = <String, String>{};
    for (var i = 0; i < state.offers.length; i++) {
      byId[state.offers[i].id] = state.searchIndex[i];
    }
    return [for (final offer in filtered) byId[offer.id] ?? ''];
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.brandLime.withValues(alpha: 0.35),
      padding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: Insets.sm),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.brandGreen),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.brandGreen),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterStrip extends StatelessWidget {
  const _FilterStrip({
    required this.filter,
    required this.onOpenFilters,
    required this.onSort,
    required this.onClearStore,
  });

  final OfferFilter filter;
  final VoidCallback onOpenFilters;
  final ValueChanged<OfferSort> onSort;
  final VoidCallback onClearStore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
        children: [
          _Pill(
            label: filter.activeCount == 0 ? l10n.filters : '${l10n.filters} · ${filter.activeCount}',
            icon: Icons.tune,
            selected: filter.activeCount > 0,
            onTap: onOpenFilters,
          ),
          const SizedBox(width: Insets.sm),
          _Pill(
            label: switch (filter.sort) {
              OfferSort.smart => l10n.sortSmart,
              OfferSort.discount => l10n.sortDiscount,
              OfferSort.cheapest => l10n.sortCheapest,
              OfferSort.priciest => l10n.sortPriciest,
            },
            icon: Icons.swap_vert,
            selected: filter.sort != OfferSort.smart,
            onTap: () {
              final next = OfferSort.values[(filter.sort.index + 1) % OfferSort.values.length];
              onSort(next);
            },
          ),
          if (filter.store.isNotEmpty) ...[
            const SizedBox(width: Insets.sm),
            _Pill(
              label: filter.store,
              icon: Icons.storefront,
              selected: true,
              onTap: onClearStore,
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Material(
        color: selected ? AppTheme.brandGreen : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.pill,
          side: BorderSide(color: selected ? AppTheme.brandGreen : const Color(0xFFE3E1D8)),
        ),
        child: InkWell(
          borderRadius: Radii.pill,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
            child: Row(
              children: [
                Icon(icon, size: 16, color: selected ? AppTheme.brandLime : AppTheme.ink),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? Colors.white : AppTheme.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FailureView extends ConsumerWidget {
  const _FailureView({required this.failure});

  final Object failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 44, color: AppTheme.muted),
            const SizedBox(height: Insets.md),
            Text(l10n.staleData, textAlign: TextAlign.center),
            const SizedBox(height: Insets.lg),
            FilledButton(
              onPressed: () => ref.read(offersControllerProvider.notifier).refresh(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
