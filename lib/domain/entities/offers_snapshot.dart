import 'package:aktuel_vitrin_app/domain/entities/offer.dart';

/// A loaded catalog together with where it came from and when it was read.
final class OffersSnapshot {
  /// Creates a snapshot.
  const OffersSnapshot({
    required this.offers,
    required this.fetchedAt,
    required this.fromCache,
    required this.searchIndex,
  });

  /// The offers, in the order the site published them.
  final List<Offer> offers;

  /// When this catalog was downloaded (not when the site generated it).
  final DateTime fetchedAt;

  /// Whether this snapshot came from disk rather than the network.
  final bool fromCache;

  /// Lowercased `title brand store category` per offer, parallel to [offers].
  final List<String> searchIndex;

  /// Offers older than this are labelled stale, mirroring the site's own rule.
  static const Duration staleAfter = Duration(hours: 48);

  /// Whether this snapshot should be shown with a staleness warning.
  bool isStaleAt(DateTime now) => now.difference(fetchedAt) > staleAfter;
}
