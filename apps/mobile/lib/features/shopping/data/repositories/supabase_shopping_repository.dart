import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/money.dart';
import '../../domain/entities/shopping.dart';
import '../../domain/repositories/shopping_repository.dart';

/// Compras en Supabase. Los productos de una lista llegan por Realtime.
class SupabaseShoppingRepository implements ShoppingRepository {
  SupabaseShoppingRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ShoppingFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' || 'PGRST116' => ShoppingFailure.forbidden,
        '23514' ||
        '23503' ||
        '22P02' ||
        '23505' => ShoppingFailure.invalidInput,
        _ => ShoppingFailure.unexpected,
      };
    } on SocketException {
      throw ShoppingFailure.network;
    } on TimeoutException {
      throw ShoppingFailure.network;
    } catch (_) {
      throw ShoppingFailure.unexpected;
    }
  }

  static ShoppingItem _item(Map<String, dynamic> r) => ShoppingItem(
    id: r['id'] as String,
    householdId: r['household_id'] as String,
    listId: r['list_id'] as String,
    name: r['name'] as String,
    quantity: (r['quantity'] as num?)?.toDouble(),
    unit: r['unit'] as String?,
    category: r['category'] as String? ?? 'other',
    note: r['note'] as String?,
    priceCents: Money.centsFrom(r['estimated_price']),
    isChecked: r['is_checked'] as bool? ?? false,
    checkedBy: r['checked_by'] as String?,
    createdAt: DateTime.parse(r['created_at'] as String),
  );

  static String? _price(int? cents) =>
      cents == null ? null : Money(cents, 'XXX').toDecimalString();

  Map<String, Object?> _fields(ShoppingItem i) => {
    'name': i.name.trim(),
    'quantity': i.quantity,
    'unit': i.unit,
    'category': i.category,
    'note': i.note,
    'estimated_price': _price(i.priceCents),
  };

  @override
  Future<List<ShoppingList>> fetchLists(String householdId) => _guard(() async {
    final rows = await _client
        .from('shopping_lists')
        .select('id, household_id, name')
        .eq('household_id', householdId)
        .order('created_at', ascending: true);
    return [
      for (final r in rows)
        ShoppingList(
          id: r['id'] as String,
          householdId: r['household_id'] as String,
          name: r['name'] as String,
        ),
    ];
  });

  @override
  Future<ShoppingList> createList(String householdId, String name) =>
      _guard(() async {
        final r = await _client
            .from('shopping_lists')
            .insert({'household_id': householdId, 'name': name.trim()})
            .select('id, household_id, name')
            .single();
        return ShoppingList(
          id: r['id'] as String,
          householdId: r['household_id'] as String,
          name: r['name'] as String,
        );
      });

  @override
  Future<void> renameList(String listId, String name) => _guard(
    () => _client
        .from('shopping_lists')
        .update({'name': name.trim()})
        .eq('id', listId),
  );

  @override
  Future<void> deleteList(String listId) =>
      _guard(() => _client.from('shopping_lists').delete().eq('id', listId));

  @override
  Stream<List<ShoppingItem>> watchItems(String listId) => _client
      .from('shopping_items')
      .stream(primaryKey: ['id'])
      .eq('list_id', listId)
      .order('created_at', ascending: true)
      .map((rows) => rows.map(_item).toList())
      .handleError((Object _) => throw ShoppingFailure.network);

  @override
  Future<void> addItem(ShoppingItem item) => _guard(
    () => _client.from('shopping_items').insert({
      'id': item.id,
      'household_id': item.householdId,
      'list_id': item.listId,
      ..._fields(item),
    }),
  );

  @override
  Future<void> updateItem(ShoppingItem item) => _guard(
    () =>
        _client.from('shopping_items').update(_fields(item)).eq('id', item.id),
  );

  @override
  Future<void> setChecked(String itemId, {required bool checked}) => _guard(
    () => _client
        .from('shopping_items')
        .update({'is_checked': checked})
        .eq('id', itemId),
  );

  @override
  Future<void> deleteItem(String itemId) =>
      _guard(() => _client.from('shopping_items').delete().eq('id', itemId));

  @override
  Future<void> clearChecked(String listId) => _guard(
    () => _client
        .from('shopping_items')
        .delete()
        .eq('list_id', listId)
        .eq('is_checked', true),
  );

  @override
  Future<List<Product>> fetchFrequentProducts(
    String householdId, {
    int limit = 12,
  }) => _guard(() async {
    final rows = await _client
        .from('products')
        .select('id, name, category, default_unit, last_price, times_bought')
        .eq('household_id', householdId)
        .gt('times_bought', 0)
        .order('times_bought', ascending: false)
        .limit(limit);
    return [
      for (final r in rows)
        Product(
          id: r['id'] as String,
          name: r['name'] as String,
          category: r['category'] as String? ?? 'other',
          defaultUnit: r['default_unit'] as String?,
          lastPriceCents: Money.centsFrom(r['last_price']),
          timesBought: (r['times_bought'] as num).toInt(),
        ),
    ];
  });

  @override
  Future<List<LoyaltyCard>> fetchLoyaltyCards(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('loyalty_cards')
            .select('id, store, card_number, holder_name')
            .eq('household_id', householdId)
            .order('store', ascending: true);
        return [
          for (final r in rows)
            LoyaltyCard(
              id: r['id'] as String,
              store: r['store'] as String,
              cardNumber: r['card_number'] as String,
              holderName: r['holder_name'] as String?,
            ),
        ];
      });

  @override
  Future<void> addLoyaltyCard(
    String householdId, {
    required String store,
    required String cardNumber,
    String? holderName,
  }) => _guard(
    () => _client.from('loyalty_cards').insert({
      'household_id': householdId,
      'store': store.trim(),
      'card_number': cardNumber.trim(),
      'holder_name': holderName?.trim(),
      'created_by': _client.auth.currentUser?.id,
    }),
  );

  @override
  Future<void> deleteLoyaltyCard(String cardId) =>
      _guard(() => _client.from('loyalty_cards').delete().eq('id', cardId));
}
