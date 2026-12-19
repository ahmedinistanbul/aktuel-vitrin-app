import 'package:aktuel_vitrin_app/domain/entities/offer.dart';

/// Maps one raw JSON row from the site into an [Offer], tolerating bad rows.
abstract final class OfferDto {
  static const int _maxTitleLength = 300;
  static const int _maxUrlLength = 2000;

  /// Returns an [Offer] for [json], or `null` when the row is unusable.
  static Offer? fromJson(Map<String, dynamic> json) {
    final id = _string(json['id']);
    if (id.isEmpty) return null;
    final price = _money(json['price']);
    if (price == null || price < 0) return null;
    final image = _string(json['image'], maxLength: _maxUrlLength);
    final unitPrice = _unitPrice(json['unit_price']);
    return Offer(
      id: id,
      title: _string(json['title'], maxLength: _maxTitleLength),
      store: _string(json['store']),
      category: _string(json['category']),
      price: price,
      image: image.length >= _maxUrlLength ? '' : image,
      brand: _string(json['brand'], maxLength: _maxTitleLength),
      unit: _string(json['unit']),
      oldPrice: _money(json['old_price']),
      discountPercent: _money(json['discount_pct']),
      unitPrice: unitPrice,
      storeUrl: _string(json['url'], maxLength: _maxUrlLength),
    );
  }

  static String _string(Object? value, {int maxLength = 120}) {
    if (value is! String) return '';
    final trimmed = value.trim();
    return trimmed.length <= maxLength ? trimmed : trimmed.substring(0, maxLength);
  }

  static double? _money(Object? value) {
    final parsed = switch (value) {
      num v => v.toDouble(),
      String v => double.tryParse(v.replaceAll(',', '.')),
      _ => null,
    };
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }

  static ({double value, String unit})? _unitPrice(Object? value) {
    if (value is! Map) return null;
    final amount = _money(value['value']);
    if (amount == null) return null;
    return (value: amount, unit: _string(value['unit'], maxLength: 24));
  }
}
