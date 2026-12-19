/// One line of the user's shopping list: an offer and how many of it.
final class SavedItem {
  /// Creates a saved item.
  const SavedItem({required this.offerId, this.quantity = 1});

  /// The offer this line points at.
  final String offerId;

  /// How many units the user wants.
  final int quantity;

  /// Returns a copy with a new quantity.
  SavedItem withQuantity(int value) => SavedItem(offerId: offerId, quantity: value);

  /// JSON form, so the list survives a restart.
  Map<String, Object?> toJson() => {'id': offerId, 'q': quantity};

  /// Reads a line written by [toJson]; returns `null` for a malformed row.
  static SavedItem? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final quantity = json['q'];
    if (id is! String || id.isEmpty) return null;
    final count = quantity is num ? quantity.toInt() : 1;
    if (count < 1) return null;
    return SavedItem(offerId: id, quantity: count);
  }
}
