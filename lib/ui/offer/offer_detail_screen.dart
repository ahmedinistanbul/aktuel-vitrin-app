import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';
import 'package:aktuel_vitrin_app/domain/usecases/cheaper_alternative.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:aktuel_vitrin_app/ui/shared/bidi.dart';
import 'package:aktuel_vitrin_app/ui/shared/price_format.dart';
import 'package:aktuel_vitrin_app/ui/shared/safe_product_image.dart';
import 'package:aktuel_vitrin_app/ui/shared/store_link.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A single offer, rendered from the catalog already on the device.
final class OfferDetailScreen extends ConsumerWidget {
  /// Creates the screen for [offerId].
  const OfferDetailScreen({required this.offerId, super.key});

  /// The offer identifier from the route.
  final String offerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(offersControllerProvider);
    final offers = state is OffersReady ? state.offers : const <Offer>[];
    final matches = offers.where((offer) => offer.id == offerId);
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: Center(child: Text(l10n.offerNotFound)),
      );
    }
    final offer = matches.first;
    final cheaper = CheaperAlternative.find(offers, offer);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(StoreCatalog.nameOf(offer.store))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SafeProductImage(url: offer.image, size: 200, label: offer.title),
          ),
          const SizedBox(height: 16),
          Text(offer.title, style: text.headlineSmall),
          const SizedBox(height: 6),
          if (offer.brand.isNotEmpty)
            Text(offer.brand, style: text.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                PriceFormat.format(offer.price, Localizations.localeOf(context)),
                style: text.headlineMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (offer.oldPrice != null) ...[
                const SizedBox(width: 10),
                Text(
                  PriceFormat.format(offer.oldPrice!, Localizations.localeOf(context)),
                  style: text.bodyMedium?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          _FactRow(label: l10n.fieldStore, value: StoreCatalog.nameOf(offer.store)),
          _FactRow(
            label: l10n.fieldCategory,
            value: CategoryCatalog.labelOf(
              offer.category,
              Localizations.localeOf(context).languageCode,
            ),
          ),
          if (offer.unitPrice != null)
            _FactRow(
              label: l10n.fieldUnitPrice,
              value: Bidi.isolate(
                PriceFormat.perUnit(
                  offer.unitPrice!.value,
                  offer.unitPrice!.unit,
                  Localizations.localeOf(context),
                ),
              ),
            ),
          if (cheaper != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.cheaperTitle, style: text.labelMedium),
                    const SizedBox(height: 4),
                    Text(StoreCatalog.nameOf(cheaper.store), style: text.titleSmall),
                    const SizedBox(height: 2),
                    Text(cheaper.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      Bidi.isolate(
                        PriceFormat.perUnit(
                          cheaper.unitPrice!.value,
                          cheaper.unitPrice!.unit,
                          Localizations.localeOf(context),
                        ),
                      ),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => StoreLink.open(
              offer.storeUrl.isNotEmpty
                  ? offer.storeUrl
                  : 'https://$StoreLink.siteHost/offer/${offer.id}/',
              context,
            ),
            icon: const Icon(Icons.open_in_new),
            label: Text(l10n.openStore),
          ),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
