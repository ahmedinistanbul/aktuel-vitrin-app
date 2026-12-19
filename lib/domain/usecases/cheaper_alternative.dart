import 'package:aktuel_vitrin_app/domain/category_catalog.dart';
import 'package:aktuel_vitrin_app/domain/entities/offer.dart';

/// Finds a genuinely cheaper offer for the same thing, or says nothing.
///
/// The rule is deliberately strict, because the website once printed "nothing
/// cheaper" for an offer that had nine cheaper matches:
///
/// 1. same canonical category (raw Turkish values are mapped first);
/// 2. both offers publish a unit price;
/// 3. the unit labels are identical after trim + lower case (`l` is not `kg`);
/// 4. the candidate's price per unit is strictly lower;
/// 5. the cheapest candidate wins.
///
/// When any condition fails the app shows no claim at all, never a wrong one.
abstract final class CheaperAlternative {
  /// Returns the cheapest qualifying [Offer], or `null` when the claim cannot be made.
  static Offer? find(List<Offer> offers, Offer current) {
    final currentUnitPrice = current.unitPrice;
    if (currentUnitPrice == null) return null;
    final currentCategory = CategoryCatalog.canonical(current.category);
    final unit = currentUnitPrice.unit.trim().toLowerCase();
    if (unit.isEmpty) return null;

    Offer? best;
    for (final candidate in offers) {
      if (candidate.id == current.id) continue;
      if (CategoryCatalog.canonical(candidate.category) != currentCategory) continue;
      final candidateUnitPrice = candidate.unitPrice;
      if (candidateUnitPrice == null) continue;
      if (candidateUnitPrice.unit.trim().toLowerCase() != unit) continue;
      if (candidateUnitPrice.value >= currentUnitPrice.value) continue;
      if (best == null || candidateUnitPrice.value < best.unitPrice!.value) {
        best = candidate;
      }
    }
    return best;
  }
}
