import 'dart:async';

import '../../domain/entities/shopping.dart';
import '../../domain/repositories/shopping_repository.dart';
import '../../domain/shopping_rules.dart';

/// Compras en memoria: modo demostración y pruebas. Emite cambios como
/// Realtime y replica el catálogo (frecuentes y último precio).
class InMemoryShoppingRepository implements ShoppingRepository {
  InMemoryShoppingRepository({
    this.userId = 'demo-user',
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  factory InMemoryShoppingRepository.demo({DateTime Function()? clock}) {
    final repo = InMemoryShoppingRepository(clock: clock);
    const h = 'demo-household';
    const list = ShoppingList(
      id: 'demo-list',
      householdId: h,
      name: 'Supermercado',
    );
    repo._lists[list.id] = list;
    var n = 0;
    void item(String name, {double? qty, String? unit, int? price}) {
      final id = 'demo-item-${++n}';
      repo._items[id] = ShoppingItem(
        id: id,
        householdId: h,
        listId: list.id,
        name: name,
        quantity: qty,
        unit: unit,
        category: guessAisle(name),
        priceCents: price,
        createdAt: repo._now(),
      );
    }

    item('Leche', qty: 2, unit: 'l', price: 8550);
    item('Huevos', qty: 30, unit: 'u', price: 1200);
    item('Arroz', qty: 2, unit: 'kg', price: 6500);
    item('Plátanos', qty: 6, unit: 'u', price: 1500);
    item('Pan', price: 12000);
    item('Pollo', qty: 1.5, unit: 'kg', price: 18000);
    item('Detergente', price: 32500);
    item('Pasta dental', price: 14500);
    for (final (name, times) in [
      ('Leche', 9),
      ('Pan', 7),
      ('Huevos', 6),
      ('Café', 4),
      ('Aguacate', 3),
    ]) {
      repo._products[name.toLowerCase()] = Product(
        id: 'demo-product-$name',
        name: name,
        category: guessAisle(name),
        timesBought: times,
      );
    }
    repo._cards['demo-card'] = const LoyaltyCard(
      id: 'demo-card',
      store: 'Supermercado',
      cardNumber: '6012 3456 7890',
    );
    return repo;
  }

  final String userId;
  final DateTime Function() _now;
  final Map<String, ShoppingList> _lists = {};
  final Map<String, ShoppingItem> _items = {};
  final Map<String, Product> _products = {};
  final Map<String, LoyaltyCard> _cards = {};
  final _changes = StreamController<String>.broadcast();
  int _seq = 0;

  ShoppingFailure? nextFailure;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  List<ShoppingItem> _itemsOf(String listId) =>
      _items.values.where((i) => i.listId == listId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  void _notify(String listId) => _changes.add(listId);

  /// Simula un cambio hecho desde otro teléfono (pruebas de tiempo real).
  void simulateRemoteAdd(ShoppingItem item) {
    _items[item.id] = item;
    _notify(item.listId);
  }

  @override
  Future<List<ShoppingList>> fetchLists(String householdId) async {
    _check();
    return _lists.values.where((l) => l.householdId == householdId).toList();
  }

  @override
  Future<ShoppingList> createList(String householdId, String name) async {
    _check();
    if (validateShoppingName(name, max: 60) != null) {
      throw ShoppingFailure.invalidInput;
    }
    final list = ShoppingList(
      id: 'list-${++_seq}',
      householdId: householdId,
      name: name.trim(),
    );
    _lists[list.id] = list;
    return list;
  }

  @override
  Future<void> renameList(String listId, String name) async {
    _check();
    if (validateShoppingName(name, max: 60) != null) {
      throw ShoppingFailure.invalidInput;
    }
    final l = _lists[listId]!;
    _lists[listId] = ShoppingList(
      id: l.id,
      householdId: l.householdId,
      name: name.trim(),
    );
  }

  @override
  Future<void> deleteList(String listId) async {
    _check();
    _lists.remove(listId);
    _items.removeWhere((_, i) => i.listId == listId);
    _notify(listId);
  }

  @override
  Stream<List<ShoppingItem>> watchItems(String listId) async* {
    yield _itemsOf(listId);
    yield* _changes.stream
        .where((id) => id == listId)
        .map((_) => _itemsOf(listId));
  }

  void _validate(ShoppingItem i) {
    if (validateShoppingName(i.name) != null ||
        (i.quantity != null && i.quantity! <= 0) ||
        (i.priceCents != null && i.priceCents! < 0) ||
        _lists[i.listId]?.householdId != i.householdId) {
      throw ShoppingFailure.invalidInput;
    }
  }

  void _recordPurchase(ShoppingItem i) {
    final key = i.name.trim().toLowerCase();
    final current = _products[key];
    _products[key] = Product(
      id: current?.id ?? 'product-${++_seq}',
      name: current?.name ?? i.name.trim(),
      category: i.category,
      defaultUnit: i.unit ?? current?.defaultUnit,
      lastPriceCents: i.priceCents ?? current?.lastPriceCents,
      timesBought: (current?.timesBought ?? 0) + 1,
    );
  }

  @override
  Future<void> addItem(ShoppingItem item) async {
    _check();
    _validate(item);
    if (_items.containsKey(item.id)) return; // idempotente
    _items[item.id] = item;
    if (item.isChecked) _recordPurchase(item);
    _notify(item.listId);
  }

  @override
  Future<void> updateItem(ShoppingItem item) async {
    _check();
    _validate(item);
    _items[item.id] = item;
    _notify(item.listId);
  }

  @override
  Future<void> setChecked(String itemId, {required bool checked}) async {
    _check();
    final i = _items[itemId];
    if (i == null) return;
    if (checked && !i.isChecked) _recordPurchase(i);
    _items[itemId] = i.copyWith(isChecked: checked);
    _notify(i.listId);
  }

  @override
  Future<void> deleteItem(String itemId) async {
    _check();
    final i = _items.remove(itemId);
    if (i != null) _notify(i.listId);
  }

  @override
  Future<void> clearChecked(String listId) async {
    _check();
    _items.removeWhere((_, i) => i.listId == listId && i.isChecked);
    _notify(listId);
  }

  @override
  Future<List<Product>> fetchFrequentProducts(
    String householdId, {
    int limit = 12,
  }) async {
    _check();
    return (_products.values.toList()
          ..sort((a, b) => b.timesBought.compareTo(a.timesBought)))
        .take(limit)
        .toList();
  }

  @override
  Future<List<LoyaltyCard>> fetchLoyaltyCards(String householdId) async {
    _check();
    return _cards.values.toList()..sort((a, b) => a.store.compareTo(b.store));
  }

  @override
  Future<void> addLoyaltyCard(
    String householdId, {
    required String store,
    required String cardNumber,
    String? holderName,
  }) async {
    _check();
    if (validateShoppingName(store, max: 60) != null ||
        cardNumber.trim().isEmpty) {
      throw ShoppingFailure.invalidInput;
    }
    final id = 'card-${++_seq}';
    _cards[id] = LoyaltyCard(
      id: id,
      store: store.trim(),
      cardNumber: cardNumber.trim(),
      holderName: holderName?.trim(),
    );
  }

  @override
  Future<void> deleteLoyaltyCard(String cardId) async {
    _check();
    _cards.remove(cardId);
  }
}
