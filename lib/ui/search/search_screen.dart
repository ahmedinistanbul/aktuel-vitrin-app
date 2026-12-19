import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/usecases/search_offers.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:aktuel_vitrin_app/ui/offers/offer_card.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The queries the user ran this session, newest first.
final class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  /// Records a query, keeping the newest [limit] and dropping duplicates.
  void remember(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) return;
    state = [trimmed, ...state.where((entry) => entry != trimmed)].take(limit).toList();
  }

  /// Forgets every query.
  void clear() => state = const [];

  /// How many queries are kept.
  static const int limit = 6;
}

/// Recent search queries.
final recentSearchesProvider = NotifierProvider<RecentSearchesNotifier, List<String>>(
  RecentSearchesNotifier.new,
);

/// A dedicated search screen: one field, live results, recent queries.
final class SearchScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    final trimmed = value.trim();
    setState(() => _query = trimmed);
    if (trimmed.length >= 2) ref.read(recentSearchesProvider.notifier).remember(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final catalog = ref.watch(offersControllerProvider);
    final offers = catalog is OffersReady ? catalog.offers : const <Offer>[];
    final index = catalog is OffersReady ? catalog.searchIndex : const <String>[];
    final results = _query.isEmpty
        ? const <Offer>[]
        : SearchOffers.call(offers: offers, searchIndex: index, query: _query);
    final recent = ref.watch(recentSearchesProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (value) => setState(() => _query = value.trim()),
          onSubmitted: _submit,
          style: const TextStyle(color: Colors.white, fontFamily: AppTheme.fontFamily),
          cursorColor: AppTheme.brandLime,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            hintStyle: const TextStyle(color: Color(0xB3FFFFFF)),
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
      ),
      body: _query.isEmpty
          ? _Prompt(recent: recent)
          : results.isEmpty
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
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.xs),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.offersCount(results.length),
                      style: theme.textTheme.labelLarge?.copyWith(color: AppTheme.muted),
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xs, Insets.lg, Insets.xl),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: Insets.md,
                      crossAxisSpacing: Insets.md,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: results.length,
                    itemBuilder: (context, index) => OfferCard(
                      offer: results[index],
                      languageCode: Localizations.localeOf(context).languageCode,
                      animationIndex: index,
                      onTap: () => context.push('/offer/${results[index].id}'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Prompt extends ConsumerWidget {
  const _Prompt({required this.recent});

  final List<String> recent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (recent.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Insets.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search, size: 40, color: AppTheme.muted),
              const SizedBox(height: Insets.sm),
              Text(l10n.searchPrompt, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(Insets.lg),
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.recentSearches, style: theme.textTheme.titleSmall)),
            TextButton(
              onPressed: () => ref.read(recentSearchesProvider.notifier).clear(),
              child: Text(l10n.clearRecent),
            ),
          ],
        ),
        const SizedBox(height: Insets.sm),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (final query in recent)
              ActionChip(
                label: Text(query),
                onPressed: () {
                  final state = context.findAncestorStateOfType<_SearchScreenState>();
                  state?._controller.text = query;
                  state?._submit(query);
                },
              ),
          ],
        ),
      ],
    );
  }
}
