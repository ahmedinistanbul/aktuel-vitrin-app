import 'dart:async';

import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/app/router.dart';
import 'package:aktuel_vitrin_app/domain/usecases/search_offers.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/offers/offer_tile.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The offers list: search, catalog, refresh and language switch.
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(offersControllerProvider);
    final locale = Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            tooltip: l10n.language,
            onSelected: (locale) => ref.read(localeProvider.notifier).locale = locale,
            itemBuilder: (context) => [
              for (final (code, label) in _languages)
                PopupMenuItem<Locale>(value: Locale(code), child: Text(label)),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.retry,
            onPressed: () => ref.read(offersControllerProvider.notifier).refresh(),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: l10n.about,
            onPressed: () => context.push(Routes.about),
          ),
        ],
      ),
      body: switch (state) {
        OffersLoading() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(l10n.loading),
            ],
          ),
        ),
        OffersFailed(:final failure) => _FailureView(failure: failure),
        OffersReady ready => _ReadyView(
          state: ready,
          controller: _controller,
          onQueryChanged: _onQueryChanged,
          languageCode: locale.languageCode,
        ),
      },
    );
  }
}

class _ReadyView extends ConsumerWidget {
  const _ReadyView({
    required this.state,
    required this.controller,
    required this.onQueryChanged,
    required this.languageCode,
  });

  final OffersReady state;
  final TextEditingController controller;
  final ValueChanged<String> onQueryChanged;
  final String languageCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final query = ref.watch(searchQueryProvider);
    final visible = SearchOffers.call(
      offers: state.offers,
      searchIndex: state.searchIndex,
      query: query,
    );
    final stale = DateTime.now().toUtc().difference(state.fetchedAt) > const Duration(hours: 48);
    return Column(
      children: [
        if (state.fromCache || stale)
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.25),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              stale ? l10n.staleData : l10n.showingCached,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: TextField(
            controller: controller,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              isDense: true,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.offersCount(visible.length),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ),
        if (state.refreshing) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: visible.isEmpty
              ? Center(child: Text(l10n.noResults))
              : ListView.builder(
                  key: const PageStorageKey<String>('offers'),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final offer = visible[index];
                    return OfferTile(
                      offer: offer,
                      languageCode: languageCode,
                      onTap: () => context.push('/offer/${offer.id}'),
                    );
                  },
                ),
        ),
      ],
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(l10n.staleData, textAlign: TextAlign.center),
            const SizedBox(height: 12),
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
