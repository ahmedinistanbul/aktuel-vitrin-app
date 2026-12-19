import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/design/vitrin_tokens.dart';
import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';
import 'package:aktuel_vitrin_app/domain/usecases/cheaper_alternative.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_controller.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_state.dart';
import 'package:aktuel_vitrin_app/ui/shared/bidi.dart';
import 'package:aktuel_vitrin_app/ui/shared/price_block.dart';
import 'package:aktuel_vitrin_app/ui/shared/price_format.dart';
import 'package:aktuel_vitrin_app/ui/shared/safe_product_image.dart';
import 'package:aktuel_vitrin_app/ui/shared/store_badge.dart';
import 'package:aktuel_vitrin_app/ui/shared/store_link.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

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
    final locale = Localizations.localeOf(context);
    final webUrl = offer.storeUrl.isNotEmpty
        ? offer.storeUrl
        : 'https://${StoreLink.siteHost}/offer/${offer.id}/';
    final discount = offer.discountPercent?.round();
    return Scaffold(
      appBar: AppBar(title: Text(StoreCatalog.nameOf(offer.store)), leading: const BackButton()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.xxl),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Insets.md),
              child: Stack(
                children: [
                  Center(
                    child: SafeProductImage(url: offer.image, size: 220, label: offer.title),
                  ),
                  if (discount != null && discount > 0)
                    PositionedDirectional(
                      top: 0,
                      start: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Insets.md,
                          vertical: Insets.xs,
                        ),
                        decoration: const BoxDecoration(
                          color: AppTheme.brandLime,
                          borderRadius: Radii.pill,
                        ),
                        child: Text(
                          Bidi.isolate('−$discount%'),
                          style: text.titleSmall?.copyWith(
                            color: AppTheme.brandGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Insets.lg),
          Text(offer.title, style: text.headlineSmall),
          const SizedBox(height: Insets.xs),
          Row(
            children: [
              StoreBadge(slug: offer.store, storeName: StoreCatalog.nameOf(offer.store)),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Text(
                  CategoryCatalog.labelOf(offer.category, locale.languageCode),
                  style: text.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: Insets.lg),
          PriceBlock.large(
            price: offer.price,
            oldPrice: offer.oldPrice,
            unitPrice: offer.unitPrice,
          ),
          const SizedBox(height: Insets.lg),
          Card(
            child: Column(
              children: [
                _FactRow(label: l10n.fieldStore, value: StoreCatalog.nameOf(offer.store)),
                const Divider(height: 1),
                _FactRow(
                  label: l10n.fieldCategory,
                  value: CategoryCatalog.labelOf(offer.category, locale.languageCode),
                ),
                if (offer.unitPrice != null) ...[
                  const Divider(height: 1),
                  _FactRow(
                    label: l10n.fieldUnitPrice,
                    value: Bidi.isolate(
                      PriceFormat.perUnit(offer.unitPrice!.value, offer.unitPrice!.unit, locale),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (cheaper != null) ...[
            const SizedBox(height: Insets.lg),
            // A cheaper match is a row, not a second product page: 88dp tall,
            // the strip says why it is here, the row says what it costs.
            SizedBox(
              height: 88,
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => OfferDetailScreen(offerId: cheaper.id)),
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(Insets.sm),
                        child: SafeProductImage(url: cheaper.image, size: 64, label: cheaper.title),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: const BoxDecoration(
                                    color: VitrinColors.limeSoft,
                                    borderRadius: Radii.sm8,
                                  ),
                                  child: Text(
                                    l10n.cheaperTitle,
                                    style: VitrinType.badge.copyWith(color: VitrinColors.limeInk),
                                  ),
                                ),
                                const SizedBox(width: Insets.sm),
                                Text(
                                  StoreCatalog.nameOf(cheaper.store),
                                  style: VitrinType.label.copyWith(color: VitrinColors.muted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cheaper.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VitrinType.bodyStrong,
                            ),
                            const SizedBox(height: 2),
                            PriceBlock.row(price: cheaper.price, oldPrice: cheaper.oldPrice),
                          ],
                        ),
                      ),
                      const SizedBox(width: Insets.md),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: Insets.xl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      text:
                          '${offer.title} — ${Bidi.isolate(PriceFormat.format(offer.price, locale))}\n$webUrl',
                      subject: offer.title,
                    ),
                  ),
                  icon: const Icon(Icons.ios_share),
                  label: Text(
                    l10n.share,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: AppTheme.brandGreen),
                    foregroundColor: AppTheme.brandGreen,
                    shape: const RoundedRectangleBorder(borderRadius: Radii.card),
                  ),
                ),
              ),
              const SizedBox(width: Insets.md),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () => StoreLink.open(webUrl, context),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.openStore),
                ),
              ),
            ],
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
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.md),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.bodySmall)),
          const SizedBox(width: Insets.md),
          Flexible(
            child: Text(value, textAlign: TextAlign.end, style: text.titleSmall),
          ),
        ],
      ),
    );
  }
}
