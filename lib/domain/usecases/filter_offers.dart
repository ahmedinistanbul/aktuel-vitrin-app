import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';

/// How the list is ordered.
enum OfferSort {
  /// Highest discount first, then the lower price: the site's own default.
  smart,

  /// Highest discount percentage first.
  discount,

  /// Cheapest price first.
  cheapest,

  /// Most expensive price first.
  priciest,
}

/// The discount tiers the site offers as chips.
enum DiscountTier {
  /// Any discount.
  any(0),

  /// 20% and above.
  twenty(20),

  /// 30% and above.
  thirty(30),

  /// 50% and above.
  fifty(50);

  const DiscountTier(this.minimumPercent);

  /// Lowest discount percentage that matches this tier.
  final int minimumPercent;
}

/// The price bands the site offers as chips, in Turkish lira.
enum PriceBand {
  /// Any price.
  any,

  /// Under 50 ₺.
  under50,

  /// 50 to 100 ₺.
  mid,

  /// 100 to 200 ₺.
  high,

  /// 200 ₺ and above.
  premium,
}

/// Everything the user has narrowed the list to.
final class OfferFilter {
  /// Creates a filter; every field defaults to "no restriction".
  const OfferFilter({
    this.store = '',
    this.category = '',
    this.discount = DiscountTier.any,
    this.price = PriceBand.any,
    this.sort = OfferSort.smart,
  });

  /// Store slug, or empty for all stores.
  final String store;

  /// Canonical category slug, or empty for all categories.
  ///
  /// Stored canonical: the catalog carries both canonical slugs and raw Turkish
  /// labels (525 offers), so a raw value would silently match nothing.
  final String category;

  /// Minimum discount tier.
  final DiscountTier discount;

  /// Price band.
  final PriceBand price;

  /// Ordering.
  final OfferSort sort;

  /// Whether any restriction beyond ordering is active.
  bool get isNarrowed =>
      store.isNotEmpty ||
      category.isNotEmpty ||
      discount != DiscountTier.any ||
      price != PriceBand.any;

  /// Number of active restrictions, shown on the filter button.
  int get activeCount => [
    store.isNotEmpty,
    category.isNotEmpty,
    discount != DiscountTier.any,
    price != PriceBand.any,
  ].where((active) => active).length;

  /// Returns a copy with the named fields replaced.
  OfferFilter copyWith({
    String? store,
    String? category,
    DiscountTier? discount,
    PriceBand? price,
    OfferSort? sort,
  }) {
    return OfferFilter(
      store: store ?? this.store,
      category: category ?? this.category,
      discount: discount ?? this.discount,
      price: price ?? this.price,
      sort: sort ?? this.sort,
    );
  }

  /// Whether [offer] passes every restriction in this filter.
  bool matches(Offer offer) {
    if (store.isNotEmpty && offer.store != store) return false;
    if (category.isNotEmpty && CategoryCatalog.canonical(offer.category) != category) return false;
    if (discount != DiscountTier.any && (offer.discountPercent ?? 0) < discount.minimumPercent) {
      return false;
    }
    return switch (price) {
      PriceBand.any => true,
      PriceBand.under50 => offer.price < 50,
      PriceBand.mid => offer.price >= 50 && offer.price < 100,
      PriceBand.high => offer.price >= 100 && offer.price < 200,
      PriceBand.premium => offer.price >= 200,
    };
  }

  /// Applies the filter and the ordering to [offers].
  List<Offer> apply(List<Offer> offers) {
    final kept = offers.where(matches).toList(growable: false);
    final sorted = [...kept]
      ..sort(switch (sort) {
        OfferSort.smart => _bySmart,
        OfferSort.discount => (a, b) => (b.discountPercent ?? 0).compareTo(a.discountPercent ?? 0),
        OfferSort.cheapest => (a, b) => a.price.compareTo(b.price),
        OfferSort.priciest => (a, b) => b.price.compareTo(a.price),
      });
    return sorted;
  }

  static int _bySmart(Offer a, Offer b) {
    final byDiscount = (b.discountPercent ?? 0).compareTo(a.discountPercent ?? 0);
    if (byDiscount != 0) return byDiscount;
    return a.price.compareTo(b.price);
  }
}
