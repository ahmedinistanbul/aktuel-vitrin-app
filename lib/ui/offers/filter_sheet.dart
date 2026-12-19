import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';
import 'package:aktuel_vitrin_app/domain/usecases/filter_offers.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The full filter sheet: stores, categories, discount tiers, price bands and order.
final class FilterSheet extends StatefulWidget {
  /// Creates the sheet.
  const FilterSheet({
    required this.filter,
    required this.offers,
    required this.languageCode,
    super.key,
  });

  /// The filter the sheet starts from.
  final OfferFilter filter;

  /// The whole catalog, used to list the stores and categories that exist.
  final List<Offer> offers;

  /// Active locale, used for category labels.
  final String languageCode;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late OfferFilter _draft = widget.filter;

  List<String> get _stores {
    final seen = <String>{};
    for (final offer in widget.offers) {
      seen.add(offer.store);
    }
    final list = seen.toList()..sort();
    return list;
  }

  List<String> get _categories {
    final seen = <String>{};
    for (final offer in widget.offers) {
      seen.add(CategoryCatalog.canonical(offer.category));
    }
    final list = seen.toList()..sort();
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final matching = _draft.apply(widget.offers).length;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, controller) {
        return Column(
          children: [
            const SizedBox(height: Insets.sm),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: Radii.pill,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.sm, Insets.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l10n.filters, style: theme.textTheme.titleLarge),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _draft = OfferFilter(sort: _draft.sort)),
                    child: Text(l10n.clearAll),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.lg),
                children: [
                  _Section(
                    title: l10n.sortBy,
                    children: [
                      for (final option in OfferSort.values)
                        _Chip(
                          label: switch (option) {
                            OfferSort.smart => l10n.sortSmart,
                            OfferSort.discount => l10n.sortDiscount,
                            OfferSort.cheapest => l10n.sortCheapest,
                            OfferSort.priciest => l10n.sortPriciest,
                          },
                          selected: _draft.sort == option,
                          onTap: () => setState(() => _draft = _draft.copyWith(sort: option)),
                        ),
                    ],
                  ),
                  _Section(
                    title: l10n.stores,
                    children: [
                      _Chip(
                        label: l10n.all,
                        selected: _draft.store.isEmpty,
                        onTap: () => setState(() => _draft = _draft.copyWith(store: '')),
                      ),
                      for (final slug in _stores)
                        _Chip(
                          label: StoreCatalog.nameOf(slug),
                          selected: _draft.store == slug,
                          onTap: () => setState(() => _draft = _draft.copyWith(store: slug)),
                        ),
                    ],
                  ),
                  _Section(
                    title: l10n.discount,
                    children: [
                      for (final tier in DiscountTier.values)
                        _Chip(
                          label: tier == DiscountTier.any
                              ? l10n.all
                              : l10n.discountFrom(tier.minimumPercent),
                          selected: _draft.discount == tier,
                          onTap: () => setState(() => _draft = _draft.copyWith(discount: tier)),
                        ),
                    ],
                  ),
                  _Section(
                    title: l10n.price,
                    children: [
                      for (final band in PriceBand.values)
                        _Chip(
                          label: switch (band) {
                            PriceBand.any => l10n.all,
                            PriceBand.under50 => '0–50 ₺',
                            PriceBand.mid => '50–100 ₺',
                            PriceBand.high => '100–200 ₺',
                            PriceBand.premium => '200 ₺+',
                          },
                          selected: _draft.price == band,
                          onTap: () => setState(() => _draft = _draft.copyWith(price: band)),
                        ),
                    ],
                  ),
                  _Section(
                    title: l10n.categories,
                    children: [
                      _Chip(
                        label: l10n.all,
                        selected: _draft.category.isEmpty,
                        onTap: () => setState(() => _draft = _draft.copyWith(category: '')),
                      ),
                      for (final category in _categories)
                        _Chip(
                          label: CategoryCatalog.labelOf(category, widget.languageCode),
                          selected: _draft.category == category,
                          onTap: () => setState(() => _draft = _draft.copyWith(category: category)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, Insets.lg),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(_draft),
                  child: Text(l10n.apply(matching)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: Insets.lg, bottom: Insets.sm),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        Wrap(spacing: Insets.sm, runSpacing: Insets.sm, children: children),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected ? AppTheme.brandLime : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.pill,
        side: BorderSide(
          color: selected ? AppTheme.brandGreen : const Color(0xFFE3E1D8),
        ),
      ),
      child: InkWell(
        borderRadius: Radii.pill,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected ? AppTheme.brandGreen : AppTheme.ink,
            ),
          ),
        ),
      ),
    );
  }
}
