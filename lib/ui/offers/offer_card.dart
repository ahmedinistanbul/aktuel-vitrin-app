import 'dart:async';

import 'package:aktuel_vitrin_app/design/vitrin_tokens.dart';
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

/// One offer as a card in the two-column grid (direction A).
///
/// Structure and sizes follow `spec/02-components.md`: a 4:3 photo plate with a
/// photo capped at 100dp, the discount and store badges on the plate, the add
/// button at its bottom-end corner, then a fixed-height text block so a long
/// Arabic title cannot make one card taller than its neighbour.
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
  static const double imageSize = VitrinLayout.cardImage;

  @override
  ConsumerState<OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends ConsumerState<OfferCard> {
  @override
  void initState() {
    super.initState();
    // The first screenful is fetched right away so the grid never shows empty
    // plates on the way in; later cards load as they scroll.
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
    final locale = Localizations.localeOf(context);
    // Titles are Turkish: they are laid out left to right even in the Arabic UI,
    // so the second line ends where the ellipsis is. They still sit on the
    // reading edge of the interface, which is the right one in Arabic.
    final titleAlign = Directionality.of(context) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left;
    final discount = offer.discountPercent?.round();
    final oldPrice = offer.oldPrice;
    final unitPrice = offer.unitPrice;
    final saved = ref.watch(savedListProvider).valueOrNull ?? const [];
    var quantity = 0;
    for (final item in saved) {
      if (item.offerId == offer.id) quantity = item.quantity;
    }
    return RepaintBoundary(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const ColoredBox(color: VitrinColors.plate),
                        Center(
                          child: SafeProductImage(
                            url: offer.image,
                            size: OfferCard.imageSize,
                            label: offer.title,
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
                          child: _AddButton(offerId: offer.id, quantity: quantity),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Insets.md, Insets.sm, Insets.md, Insets.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: VitrinLayout.cardTitleTwoLines,
                          // Turkish titles keep their own left-to-right layout:
                          // laid out as an RTL paragraph the ellipsis lands at
                          // the start of the second line instead of its end.
                          child: Text(
                            offer.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            textAlign: titleAlign,
                            style: VitrinType.bodyStrong,
                          ),
                        ),
                        const SizedBox(height: Insets.xs),
                        Text(
                          CategoryCatalog.labelOf(offer.category, widget.languageCode),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VitrinType.label,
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
                                style: VitrinType.title.copyWith(color: VitrinColors.green),
                              ),
                            ),
                            if (oldPrice != null) ...[
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  Bidi.isolate(PriceFormat.format(oldPrice, locale)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: VitrinType.label.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (unitPrice != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            Bidi.isolate(
                              PriceFormat.perUnit(unitPrice.value, unitPrice.unit, locale),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VitrinType.caption,
                          ),
                        ],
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
          delay: Motion.stagger * (widget.animationIndex.clamp(0, 8)),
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: const BoxDecoration(color: VitrinColors.lime, borderRadius: Radii.sm8),
      // The minus must stay in front of the number in Arabic too, so the run is
      // isolated: without it the renderer reorders it to "38%−".
      child: Text(Bidi.isolate('−$percent%'), style: VitrinType.badge),
    );
  }
}

class _AddButton extends ConsumerWidget {
  const _AddButton({required this.offerId, required this.quantity});

  final String offerId;
  final int quantity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = quantity > 0;
    return Material(
      color: saved ? VitrinColors.lime : VitrinColors.green,
      borderRadius: Radii.sm10,
      child: InkWell(
        borderRadius: Radii.sm10,
        onTap: () => ref.read(savedListProvider.notifier).add(offerId),
        child: Tooltip(
          message: l10n.addToList,
          child: SizedBox(
            width: VitrinLayout.minTapCompact,
            height: VitrinLayout.minTapCompact,
            child: saved
                ? Center(child: Text('$quantity', style: VitrinType.badge))
                : const Icon(Icons.add, size: 18, color: VitrinColors.lime),
          ),
        ),
      ),
    );
  }
}
