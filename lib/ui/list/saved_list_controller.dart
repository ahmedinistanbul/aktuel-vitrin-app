import 'package:aktuel_vitrin_app/data/sources/saved_list_store.dart';
import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The on-disk store for the shopping list.
final savedListStoreProvider = Provider<SavedListStore>((ref) => SavedListStore());

/// The user's shopping list, loaded once and written back on every change.
class SavedListNotifier extends AsyncNotifier<List<SavedItem>> {
  @override
  Future<List<SavedItem>> build() => ref.watch(savedListStoreProvider).read();

  List<SavedItem> get _items => state.valueOrNull ?? const [];

  /// Adds one unit of [offerId], or increments it when it is already there.
  Future<void> add(String offerId) async {
    final items = [..._items];
    final index = items.indexWhere((item) => item.offerId == offerId);
    if (index == -1) {
      items.add(SavedItem(offerId: offerId));
    } else {
      items[index] = items[index].withQuantity(items[index].quantity + 1);
    }
    await _save(items);
  }

  /// Sets the quantity of [offerId]; zero or less removes the line.
  Future<void> setQuantity(String offerId, int quantity) async {
    final items = [..._items];
    final index = items.indexWhere((item) => item.offerId == offerId);
    if (index == -1) return;
    if (quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].withQuantity(quantity);
    }
    await _save(items);
  }

  /// Removes [offerId] from the list.
  Future<void> remove(String offerId) async {
    final items = [..._items]..removeWhere((item) => item.offerId == offerId);
    await _save(items);
  }

  /// Empties the list.
  Future<void> clear() async => _save(const []);

  /// How many units of [offerId] the list holds.
  int quantityOf(String offerId) {
    for (final item in _items) {
      if (item.offerId == offerId) return item.quantity;
    }
    return 0;
  }

  Future<void> _save(List<SavedItem> items) async {
    state = AsyncData(items);
    await ref.read(savedListStoreProvider).write(items);
  }
}

/// The shopping list state.
final savedListProvider = AsyncNotifierProvider<SavedListNotifier, List<SavedItem>>(
  SavedListNotifier.new,
);
