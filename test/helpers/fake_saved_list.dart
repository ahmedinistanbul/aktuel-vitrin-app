import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


// ignore_for_file: public_member_api_docs

/// An in-memory shopping list for widget tests and screenshots.
///
/// The real notifier reads a file through path_provider, which a widget test
/// cannot resolve; the persistence itself is covered by the store unit tests.
final class FakeSavedListNotifier extends SavedListNotifier {
  FakeSavedListNotifier(this.initial);

  /// The list the fake starts from.
  final List<SavedItem> initial;

  @override
  Future<List<SavedItem>> build() async => initial;

  @override
  Future<void> add(String offerId) async {
    final items = [...(state.valueOrNull ?? const <SavedItem>[])];
    final index = items.indexWhere((item) => item.offerId == offerId);
    if (index == -1) {
      items.add(SavedItem(offerId: offerId));
    } else {
      items[index] = items[index].withQuantity(items[index].quantity + 1);
    }
    state = AsyncData(items);
  }

  @override
  Future<void> setQuantity(String offerId, int quantity) async {
    final items = [...(state.valueOrNull ?? const <SavedItem>[])]
      ..removeWhere((item) => item.offerId == offerId);
    if (quantity > 0) items.add(SavedItem(offerId: offerId, quantity: quantity));
    state = AsyncData(items);
  }

  @override
  Future<void> remove(String offerId) async {
    final items = [...(state.valueOrNull ?? const <SavedItem>[])]
      ..removeWhere((item) => item.offerId == offerId);
    state = AsyncData(items);
  }

  @override
  Future<void> clear() async => state = const AsyncData([]);
}
