import 'dart:async';

import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/store_catalog.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_controller.dart';
import 'package:aktuel_vitrin_app/ui/shared/bidi.dart';
import 'package:aktuel_vitrin_app/ui/shared/image_cache.dart';
import 'package:aktuel_vitrin_app/ui/shared/image_hosts.dart';
import 'package:aktuel_vitrin_app/ui/shared/price_format.dart';
import 'package:aktuel_vitrin_app/ui/shared/safe_product_image.dart';
import 'package:aktuel_vitrin_app/ui/shared/store_badge.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One offer as a card in the two-column grid.
///
/// The card carries the three things a shopper decides on: how big the discount
/// is, what it costs now versus before, and which chain is selling it.
final class OfferCard extends ConsumerStatefulWidget {
  /// Creates the card.
  const OfferCard({
    required this.offer,
    required this.languageCode,
    this.onTap,
    this.animationIndex = 0,
    super.key,
  });

  /// The offer to render.
  final Offer offer;

  /// Active locale, used for the category label.
  final String languageCode;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  /// Position in the grid, used to stagger the entrance animation.
  final int animationIndex;

  /// Cards this far down the list warm their image before it is scrolled into view.
  static const int prefetchLimit = 6;

  /// The square the card draws its photo in, in logical pixels.
  static const double imageSize = 108;

  @override
  ConsumerState<OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends ConsumerState<OfferCard> {
  @override
  void initState() {
    super.initState();
    // The first screenful is fetched right away so the grid never shows empty
    // squares on the way in; later cards load as they scroll.
    if (widget.animationIndex < OfferCard.prefetchLimit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final offer = widget.offer;
        if (offer.image.isEmpty || !ImageHosts.isAllowed(offer.image)) return;
        if (SafeProductImage.debugImagesEnabled) return;
        // Decode at the size the card will draw, never at the CDN's full
        // resolution: an unbounded precache would hold 3840px images in memory.
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final decode = (OfferCard.imageSize * dpr).round();
        unawaited(
          precacheImage(
            ResizeImage(
              CachedNetworkImageProvider(offer.image, cacheManager: ProductImageCache.manager),
              width: decode,
              height: decode,
            ),
            context,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final animationIndex = widget.animationIndex;
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final locale = Localizations.localeOf(context);
    final discount = offer.discountPercent?.round();
    final oldPrice = offer.oldPrice;
    return RepaintBoundary(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(
                          color: const Color(0xFFF3F2EC),
                          child: Center(
                            child: SafeProductImage(
                              url: offer.image,
                              size: OfferCard.imageSize,
                              label: offer.title,
                            ),
                          ),
                        ),
                        if (discount != null && discount > 0)
                          PositionedDirectional(
                            top: Insets.sm,
                            start: Insets.sm,
                            child: _DiscountBadge(percent: discount),
                          ),
                        PositionedDirectional(
                          top: Insets.sm,
                          end: Insets.sm,
                          child: StoreBadge(
                            slug: offer.store,
                            storeName: StoreCatalog.nameOf(offer.store),
                          ),
                        ),
                        PositionedDirectional(
                          bottom: Insets.sm,
                          end: Insets.sm,
                          child: _AddButton(offerId: offer.id),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Insets.md, Insets.sm, Insets.md, Insets.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: Insets.xs),
                        Text(
                          CategoryCatalog.labelOf(offer.category, widget.languageCode),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                        const SizedBox(height: Insets.sm),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              child: Text(
                                Bidi.isolate(PriceFormat.format(offer.price, locale)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium?.copyWith(
                                  color: AppTheme.brandGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (oldPrice != null) ...[
                              const SizedBox(width: Insets.xs + 2),
                              Flexible(
                                child: Text(
                                  Bidi.isolate(PriceFormat.format(oldPrice, locale)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: AppTheme.muted,
                                  ),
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
        )
        .animate()
        .fadeIn(
          duration: Motion.normal,
          // A capped stagger keeps a long list from feeling slow to arrive.
          delay: Motion.stagger * (animationIndex.clamp(0, 8)),
        )
        .slideY(begin: 0.04, end: 0, curve: Curves.easeOutCubic);
  }
}

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: 2),
      decoration: const BoxDecoration(color: AppTheme.brandLime, borderRadius: Radii.pill),
      child: Text(
        '−$percent%',
        style: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppTheme.brandGreen,
        ),
      ),
    );
  }
}

class _AddButton extends ConsumerWidget {
  const _AddButton({required this.offerId});

  final String offerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(savedListProvider).valueOrNull ?? const [];
    var quantity = 0;
    for (final item in saved) {
      if (item.offerId == offerId) quantity = item.quantity;
    }
    return Material(
      color: quantity > 0 ? AppTheme.brandLime : AppTheme.brandGreen,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => ref.read(savedListProvider.notifier).add(offerId),
        child: Tooltip(
          message: l10n.addToList,
          child: SizedBox(
            width: 36,
            height: 36,
            child: quantity > 0
                ? Center(
                    child: Text(
                      '$quantity',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.brandGreen,
                      ),
                    ),
                  )
                : const Icon(Icons.add, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
