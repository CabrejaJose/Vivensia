import '../entities/shopping.dart';

enum ShoppingFailure implements Exception {
  network,
  forbidden,
  invalidInput,
  unexpected,
}

/// Compras del hogar. Lanzan [ShoppingFailure].
abstract interface class ShoppingRepository {
  Future<List<ShoppingList>> fetchLists(String householdId);
  Future<ShoppingList> createList(String householdId, String name);
  Future<void> renameList(String listId, String name);
  Future<void> deleteList(String listId);

  /// Productos de una lista y sus cambios en tiempo real.
  Stream<List<ShoppingItem>> watchItems(String listId);

  Future<void> addItem(ShoppingItem item);
  Future<void> updateItem(ShoppingItem item);
  Future<void> setChecked(String itemId, {required bool checked});
  Future<void> deleteItem(String itemId);
  Future<void> clearChecked(String listId);

  /// Productos más comprados del hogar.
  Future<List<Product>> fetchFrequentProducts(
    String householdId, {
    int limit = 12,
  });

  Future<List<LoyaltyCard>> fetchLoyaltyCards(String householdId);
  Future<void> addLoyaltyCard(
    String householdId, {
    required String store,
    required String cardNumber,
    String? holderName,
  });
  Future<void> deleteLoyaltyCard(String cardId);
}
