import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';
import 'package:aktuel_vitrin_app/domain/usecases/list_totals.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:aktuel_vitrin_app/ui/shared/bidi.dart';
import 'package:aktuel_vitrin_app/ui/shared/price_format.dart';
import 'package:aktuel_vitrin_app/ui/shared/safe_product_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// "قائمتي": the offers the user saved, with quantities and the cost per chain.
final class SavedListScreen extends ConsumerWidget {
  /// Creates the screen.
  const SavedListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final locale = Localizations.localeOf(context);
    final saved = ref.watch(savedListProvider).valueOrNull ?? const [];
    final catalog = ref.watch(offersControllerProvider);
    final offers = catalog is OffersReady ? catalog.offers : const <Offer>[];
    final byId = {for (final offer in offers) offer.id: offer};
    final lines = [
      for (final item in saved)
        if (byId[item.offerId] != null) (item: item, offer: byId[item.offerId]!),
    ];
    final chains = ListTotals.perChain(saved, offers);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myList),
        actions: [
          if (lines.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.clearList,
              onPressed: () => ref.read(savedListProvider.notifier).clear(),
            ),
        ],
      ),
      body: lines.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(Insets.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_basket_outlined, size: 44, color: AppTheme.muted),
                    const SizedBox(height: Insets.md),
                    Text(l10n.emptyList, textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.xxl),
              children: [
                for (final line in lines) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Insets.md),
                      child: Row(
                        children: [
                          SafeProductImage(
                            url: line.offer.image,
                            size: 56,
                            label: line.offer.title,
                          ),
                          const SizedBox(width: Insets.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line.offer.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(StoreCatalog.nameOf(line.offer.store), style: text.bodySmall),
                                const SizedBox(height: Insets.xs),
                                Text(
                                  Bidi.isolate(PriceFormat.format(line.offer.price, locale)),
                                  style: text.titleSmall?.copyWith(color: AppTheme.brandGreen),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: Insets.sm),
                          _Stepper(
                            quantity: line.item.quantity,
                            onMinus: () => ref
                                .read(savedListProvider.notifier)
                                .setQuantity(line.item.offerId, line.item.quantity - 1),
                            onPlus: () =>
                                ref.read(savedListProvider.notifier).add(line.item.offerId),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Insets.sm),
                ],
                const SizedBox(height: Insets.md),
                Text(l10n.perChain, style: text.titleMedium),
                const SizedBox(height: Insets.sm),
                for (final chain in chains)
                  Card(
                    margin: const EdgeInsets.only(bottom: Insets.sm),
                    child: ListTile(
                      leading: const Icon(Icons.storefront, color: AppTheme.brandGreen),
                      title: Text(StoreCatalog.nameOf(chain.store), style: text.titleSmall),
                      subtitle: chain.isComplete ? null : Text(l10n.missingItems(chain.missing)),
                      trailing: Text(
                        Bidi.isolate(PriceFormat.format(chain.total, locale)),
                        style: text.titleMedium?.copyWith(
                          color: chain.isComplete ? AppTheme.brandGreen : AppTheme.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.quantity, required this.onMinus, required this.onPlus});

  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: onMinus,
          // A screen reader must hear what the button does, not just "button".
          tooltip: AppLocalizations.of(context).decreaseQuantity,
          icon: const Icon(Icons.remove, size: 18),
          visualDensity: VisualDensity.compact,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
          child: Text('$quantity', style: Theme.of(context).textTheme.titleSmall),
        ),
        IconButton.filled(
          onPressed: onPlus,
          tooltip: AppLocalizations.of(context).increaseQuantity,
          icon: const Icon(Icons.add, size: 18),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
