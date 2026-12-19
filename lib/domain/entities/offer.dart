/// One supermarket offer, as published by the offers site.
final class Offer {
  /// Creates an offer.
  const Offer({
    required this.id,
    required this.title,
    required this.store,
    required this.category,
    required this.price,
    required this.image,
    this.brand = '',
    this.unit = '',
    this.oldPrice,
    this.discountPercent,
    this.unitPrice,
    this.storeUrl = '',
  });

  /// Stable identifier used in URLs and deep links.
  final String id;

  /// Product name, in Turkish, exactly as the shelf and the site show it.
  final String title;

  /// Store slug, for example `sok`.
  final String store;

  /// Category slug, for example `cleaning`.
  final String category;

  /// Current price in Turkish lira.
  final double price;

  /// Image URL on the store's own CDN, or empty when the offer has none.
  final String image;

  /// Brand name when the source published one, otherwise empty.
  final String brand;

  /// Unit size as published, for example `1 lt`, otherwise empty.
  final String unit;

  /// Price before the discount, when the source published one.
  final double? oldPrice;

  /// Discount percentage as published, when present.
  final double? discountPercent;

  /// Price per unit and its unit label, when the source published one.
  final ({double value, String unit})? unitPrice;

  /// The store's own product page, when the snapshot published one.
  ///
  /// `page.json` does not carry it today (only `/data/offers.json` does), so this
  /// is empty for most offers; the detail screen then opens the offer page on the
  /// site instead of guessing a store URL.
  final String storeUrl;
}
