import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';
import 'package:aktuel_vitrin_app/ui/shared/bidi.dart';
import 'package:aktuel_vitrin_app/ui/shared/price_format.dart';
import 'package:aktuel_vitrin_app/ui/shared/safe_product_image.dart';
import 'package:aktuel_vitrin_app/ui/shared/store_badge.dart';
import 'package:material_ui/material_ui.dart';

/// One offer row in the list: image, title, store, category and price.
final class OfferTile extends StatelessWidget {
  /// Creates the tile.
  const OfferTile({required this.offer, required this.languageCode, this.onTap, super.key});

  /// The offer to render.
  final Offer offer;

  /// Active locale, used for the category label.
  final String languageCode;

  /// Called when the row is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final price = Bidi.isolate(PriceFormat.format(offer.price, Localizations.localeOf(context)));
    final oldPrice = offer.oldPrice;
    return RepaintBoundary(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SafeProductImage(url: offer.image, size: 72, label: offer.title),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        // Turkish title in an Arabic row: keep its own direction
                        // so the ellipsis lands at the end, not the start.
                        textDirection: TextDirection.ltr,
                        textAlign: Directionality.of(context) == TextDirection.rtl
                            ? TextAlign.right
                            : TextAlign.left,
                        style: text.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          StoreBadge(
                            slug: offer.store,
                            storeName: StoreCatalog.nameOf(offer.store),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              CategoryCatalog.labelOf(offer.category, languageCode),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(color: theme.colorScheme.outline),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            price,
                            style: text.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (oldPrice != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              PriceFormat.format(oldPrice, Localizations.localeOf(context)),
                              style: text.bodySmall?.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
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
