import 'package:aktuel_vitrin_app/domain/entities/offer.dart';
import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';

/// What one chain would charge for the whole list, and what it does not carry.
final class ChainTotal {
  /// Creates a chain total.
  const ChainTotal({
    required this.store,
    required this.total,
    required this.covered,
    required this.missing,
  });

  /// Store slug.
  final String store;

  /// Cost of the lines this chain carries.
  final double total;

  /// How many list lines it carries.
  final int covered;

  /// How many list lines it does not carry.
  final int missing;

  /// Whether the chain carries the whole list.
  bool get isComplete => missing == 0;
}

/// The arithmetic behind "قائمتي": the list cost at each chain.
///
/// Mirrors the site's rule: a chain that does not carry an item is shown as
/// missing it, never priced for it, and the comparison only ranks complete
/// baskets first.
abstract final class ListTotals {
  /// Resolves [items] against [offers] and returns a total per chain that
  /// carries at least one line, cheapest complete basket first.
  static List<ChainTotal> perChain(List<SavedItem> items, List<Offer> offers) {
    final byId = {for (final offer in offers) offer.id: offer};
    final totals = <String, ({double total, int covered})>{};
    var lines = 0;
    for (final item in items) {
      final offer = byId[item.offerId];
      if (offer == null) continue;
      lines++;
      final current = totals[offer.store] ?? (total: 0.0, covered: 0);
      totals[offer.store] = (
        total: current.total + offer.price * item.quantity,
        covered: current.covered + 1,
      );
    }
    final result = <ChainTotal>[
      for (final entry in totals.entries)
        ChainTotal(
          store: entry.key,
          total: entry.value.total,
          covered: entry.value.covered,
          missing: lines - entry.value.covered,
        ),
    ];
    return result
      ..sort((a, b) {
        if (a.isComplete != b.isComplete) return a.isComplete ? -1 : 1;
        return a.total.compareTo(b.total);
      });
  }

  /// The sum of the list at the chain that carries all of it, or `null` when no
  /// single chain does.
  static ChainTotal? cheapestComplete(List<SavedItem> items, List<Offer> offers) {
    for (final chain in perChain(items, offers)) {
      if (chain.isComplete) return chain;
    }
    return null;
  }
}
