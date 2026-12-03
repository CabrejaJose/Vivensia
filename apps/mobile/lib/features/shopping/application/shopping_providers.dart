import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/ids.dart';
import '../../households/application/household_providers.dart';
import '../data/repositories/in_memory_shopping_repository.dart';
import '../domain/entities/shopping.dart';
import '../domain/repositories/shopping_repository.dart';
import '../domain/shopping_rules.dart';

/// Por defecto, datos de demostración en memoria (se sobrescribe con
/// Supabase en `bootstrap()`).
final shoppingRepositoryProvider = Provider<ShoppingRepository>(
  (ref) => InMemoryShoppingRepository.demo(clock: ref.read(clockProvider)),
);

final shoppingListsProvider = FutureProvider<List<ShoppingList>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(shoppingRepositoryProvider).fetchLists(household.id);
}, retry: (retryCount, error) => null);

/// Lista seleccionada en la pestaña Compras (la primera por defecto).
class SelectedListController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String listId) => state = listId;
}

final selectedListIdProvider =
    NotifierProvider<SelectedListController, String?>(
      SelectedListController.new,
    );

final activeListProvider = Provider<ShoppingList?>((ref) {
  final lists = ref.watch(shoppingListsProvider).value ?? const [];
  if (lists.isEmpty) return null;
  final selected = ref.watch(selectedListIdProvider);
  return lists.firstWhere((l) => l.id == selected, orElse: () => lists.first);
});

/// Productos de una lista en tiempo real.
final listItemsProvider = StreamProvider.family<List<ShoppingItem>, String>(
  (ref, listId) => ref.watch(shoppingRepositoryProvider).watchItems(listId),
);

final frequentProductsProvider = FutureProvider<List<Product>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref
      .watch(shoppingRepositoryProvider)
      .fetchFrequentProducts(household.id);
}, retry: (retryCount, error) => null);

final loyaltyCardsProvider = FutureProvider<List<LoyaltyCard>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(shoppingRepositoryProvider).fetchLoyaltyCards(household.id);
}, retry: (retryCount, error) => null);

/// Productos pendientes de la lista activa (para Inicio).
final pendingShoppingCountProvider = Provider<int?>((ref) {
  final list = ref.watch(activeListProvider);
  if (list == null) return null;
  final items = ref.watch(listItemsProvider(list.id)).value;
  return items?.where((i) => !i.isChecked).length;
});

/// Casos de uso de compras. Lanzan [ShoppingFailure].
class ShoppingActions {
  ShoppingActions(this._ref);

  final Ref _ref;

  ShoppingRepository get _repo => _ref.read(shoppingRepositoryProvider);

  String get _householdId {
    final h = _ref.read(activeHouseholdProvider);
    if (h == null) throw ShoppingFailure.forbidden;
    return h.id;
  }

  Future<ShoppingList> createList(String name) async {
    final list = await _repo.createList(_householdId, name);
    _ref.invalidate(shoppingListsProvider);
    _ref.read(selectedListIdProvider.notifier).select(list.id);
    return list;
  }

  Future<void> renameList(String listId, String name) async {
    await _repo.renameList(listId, name);
    _ref.invalidate(shoppingListsProvider);
  }

  Future<void> deleteList(String listId) async {
    await _repo.deleteList(listId);
    _ref.invalidate(shoppingListsProvider);
  }

  /// Añade un producto evitando duplicados: si ya está pendiente, suma la
  /// cantidad. Si el catálogo conoce el producto, usa su precio y pasillo.
  Future<void> addByName(
    String listId,
    String name, {
    double? quantity,
    String? unit,
    int? priceCents,
    String? category,
    List<ShoppingItem>? current,
  }) async {
    final items =
        current ?? _ref.read(listItemsProvider(listId)).value ?? const [];
    final duplicate = findPendingDuplicate(items, name);
    if (duplicate != null) {
      final newQty = (duplicate.quantity ?? 1) + (quantity ?? 1);
      await _repo.updateItem(duplicate.copyWith(quantity: newQty));
      return;
    }
    final known =
        (_ref.read(frequentProductsProvider).value ?? const <Product>[])
            .where((p) => p.name.toLowerCase() == name.trim().toLowerCase())
            .firstOrNull;
    await _repo.addItem(
      ShoppingItem(
        id: newUuid(),
        householdId: _householdId,
        listId: listId,
        name: name.trim(),
        quantity: quantity,
        unit: unit ?? known?.defaultUnit,
        category: category ?? known?.category ?? guessAisle(name),
        priceCents: priceCents ?? known?.lastPriceCents,
        createdAt: _ref.read(clockProvider)(),
      ),
    );
  }

  Future<void> update(ShoppingItem item) => _repo.updateItem(item);

  Future<void> toggle(ShoppingItem item) async {
    await _repo.setChecked(item.id, checked: !item.isChecked);
    if (!item.isChecked) _ref.invalidate(frequentProductsProvider);
  }

  Future<void> delete(String itemId) => _repo.deleteItem(itemId);

  Future<void> clearChecked(String listId) => _repo.clearChecked(listId);

  Future<void> addLoyaltyCard({
    required String store,
    required String cardNumber,
    String? holderName,
  }) async {
    await _repo.addLoyaltyCard(
      _householdId,
      store: store,
      cardNumber: cardNumber,
      holderName: holderName,
    );
    _ref.invalidate(loyaltyCardsProvider);
  }

  Future<void> deleteLoyaltyCard(String cardId) async {
    await _repo.deleteLoyaltyCard(cardId);
    _ref.invalidate(loyaltyCardsProvider);
  }
}

final shoppingActionsProvider = Provider<ShoppingActions>(ShoppingActions.new);
