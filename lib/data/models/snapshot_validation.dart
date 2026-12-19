import 'package:aktuel_vitrin_app/domain/entities/offer.dart';

/// Why an incoming snapshot must not replace the one on disk.
enum SnapshotRejection {
  /// The payload parsed to zero offers.
  empty,

  /// Two offers share an id.
  duplicateIds,

  /// The offer count fell sharply against the last good snapshot.
  countDrop,

  /// A price or discount is outside anything the site can publish.
  absurdValue,
}

/// Gate that stops a well-formed but wrong payload from replacing a good cache.
///
/// An ETag proves identity, not correctness: a broken pipeline can publish a
/// valid JSON file with half the catalog, and the app must keep the last good
/// snapshot instead of showing an empty or doubled list.
abstract final class SnapshotValidation {
  /// Largest acceptable relative drop in offer count versus the last good run.
  static const double maxCountDropRatio = 0.30;

  /// Highest price in Turkish lira the app will accept for a single item.
  static const double maxPrice = 1000000;

  /// Returns the first [SnapshotRejection] found, or `null` when the payload is usable.
  static SnapshotRejection? check(List<Offer> offers, {int? previousCount}) {
    if (offers.isEmpty) return SnapshotRejection.empty;

    final ids = <String>{};
    for (final offer in offers) {
      if (!ids.add(offer.id)) return SnapshotRejection.duplicateIds;
      if (offer.price <= 0 || offer.price > maxPrice) return SnapshotRejection.absurdValue;
      final discount = offer.discountPercent;
      if (discount != null && (discount < 0 || discount > 100)) {
        return SnapshotRejection.absurdValue;
      }
    }

    if (previousCount != null && previousCount > 0) {
      final drop = (previousCount - offers.length) / previousCount;
      if (drop > maxCountDropRatio) return SnapshotRejection.countDrop;
    }
    return null;
  }
}
