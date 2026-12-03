import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/money.dart';
import '../../domain/entities/finance.dart';
import '../../domain/repositories/finance_repository.dart';

/// Finanzas en Supabase. RLS oculta las cuentas personales ajenas y sus
/// movimientos; aquí solo se mapean datos y errores.
class SupabaseFinanceRepository implements FinanceRepository {
  SupabaseFinanceRepository(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FinanceFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' || 'PGRST116' => FinanceFailure.forbidden,
        '23514' ||
        '23503' ||
        '23505' ||
        '22P02' ||
        '22008' => FinanceFailure.invalidInput,
        _ => FinanceFailure.unexpected,
      };
    } on SocketException {
      throw FinanceFailure.network;
    } on TimeoutException {
      throw FinanceFailure.network;
    } catch (_) {
      throw FinanceFailure.unexpected;
    }
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static String _money(int cents) => Money(cents, 'XXX').toDecimalString();

  static FinanceAccount _account(Map<String, dynamic> r) => FinanceAccount(
    id: r['id'] as String,
    householdId: r['household_id'] as String,
    name: r['name'] as String,
    kind: r['kind'] as String,
    isPersonal: r['visibility'] == 'personal',
    ownerId: r['owner_id'] as String,
    currency: (r['currency_code'] as String).trim(),
    openingCents: Money.centsFrom(r['opening_balance']) ?? 0,
    archived: r['archived'] as bool? ?? false,
  );

  static FinanceCategory _category(Map<String, dynamic> r) => FinanceCategory(
    id: r['id'] as String,
    kind: r['kind'] == 'income' ? CategoryKind.income : CategoryKind.expense,
    systemKey: r['system_key'] as String?,
    name: r['name'] as String?,
    icon: r['icon'] as String?,
  );

  static FinanceTransaction _tx(Map<String, dynamic> r) => FinanceTransaction(
    id: r['id'] as String,
    householdId: r['household_id'] as String,
    accountId: r['account_id'] as String,
    categoryId: r['category_id'] as String?,
    kind: TransactionKind.values.byName(r['kind'] as String),
    cents: Money.centsFrom(r['amount'])!,
    occurredOn: DateTime.parse(r['occurred_on'] as String),
    note: r['note'] as String?,
    paidBy: r['paid_by'] as String?,
    splits: [
      for (final s in (r['finance_splits'] as List<dynamic>? ?? const []))
        Split(
          (s as Map<String, dynamic>)['user_id'] as String,
          Money.centsFrom(s['amount'])!,
        ),
    ],
  );

  static RecurringExpense _recurring(Map<String, dynamic> r) =>
      RecurringExpense(
        id: r['id'] as String,
        accountId: r['account_id'] as String,
        categoryId: r['category_id'] as String?,
        name: r['name'] as String,
        cents: Money.centsFrom(r['amount'])!,
        frequency: RecurringFrequency.values.byName(r['frequency'] as String),
        nextDueOn: DateTime.parse(r['next_due_on'] as String),
        isSubscription: r['is_subscription'] as bool? ?? false,
        active: r['active'] as bool? ?? true,
      );

  @override
  Future<List<FinanceAccount>> fetchAccounts(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('finance_accounts')
            .select()
            .eq('household_id', householdId)
            .order('created_at', ascending: true);
        return rows.map(_account).toList();
      });

  @override
  Future<FinanceAccount> createAccount(FinanceAccount d) => _guard(() async {
    final row = await _client
        .from('finance_accounts')
        .insert({
          'household_id': d.householdId,
          'name': d.name.trim(),
          'kind': d.kind,
          'visibility': d.isPersonal ? 'personal' : 'shared',
          'owner_id': currentUserId,
          'currency_code': d.currency,
          'opening_balance': _money(d.openingCents),
        })
        .select()
        .single();
    return _account(row);
  });

  @override
  Future<void> deleteAccount(String accountId) => _guard(() async {
    final rows = await _client
        .from('finance_accounts')
        .delete()
        .eq('id', accountId)
        .select('id');
    if (rows.isEmpty) throw FinanceFailure.forbidden;
  });

  @override
  Future<List<FinanceCategory>> fetchCategories(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('finance_categories')
            .select('id, kind, system_key, name, icon')
            .eq('household_id', householdId)
            .order('created_at', ascending: true);
        return rows.map(_category).toList();
      });

  @override
  Future<FinanceCategory> createCategory(
    String householdId,
    CategoryKind kind,
    String name,
  ) => _guard(() async {
    final row = await _client
        .from('finance_categories')
        .insert({
          'household_id': householdId,
          'kind': kind.name,
          'name': name.trim(),
        })
        .select('id, kind, system_key, name, icon')
        .single();
    return _category(row);
  });

  @override
  Future<List<FinanceTransaction>> fetchTransactions(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('finance_transactions')
            .select(
              'id, household_id, account_id, category_id, kind, amount, occurred_on, note, paid_by, finance_splits(user_id, amount)',
            )
            .eq('household_id', householdId)
            .order('occurred_on', ascending: false)
            .order('created_at', ascending: false)
            .limit(500);
        return rows.map(_tx).toList();
      });

  @override
  Future<void> addTransaction(FinanceTransaction t) => _guard(() async {
    try {
      await _client.from('finance_transactions').insert({
        'id': t.id,
        'household_id': t.householdId,
        'account_id': t.accountId,
        'category_id': t.categoryId,
        'kind': t.kind.name,
        'amount': _money(t.cents),
        'occurred_on': _date(t.occurredOn),
        'note': t.note,
        'paid_by': ?t.paidBy,
      });
    } on PostgrestException catch (e) {
      if (e.code != '23505') rethrow; // reintento: ya existe
      return;
    }
    if (t.splits.isNotEmpty) {
      await _client.from('finance_splits').insert([
        for (final s in t.splits)
          {
            'transaction_id': t.id,
            'household_id': t.householdId,
            'user_id': s.userId,
            'amount': _money(s.cents),
          },
      ]);
    }
  });

  @override
  Future<void> deleteTransaction(String transactionId) => _guard(() async {
    final rows = await _client
        .from('finance_transactions')
        .delete()
        .eq('id', transactionId)
        .select('id');
    if (rows.isEmpty) throw FinanceFailure.forbidden;
  });

  @override
  Future<List<Budget>> fetchBudgets(String householdId, DateTime month) =>
      _guard(() async {
        final rows = await _client
            .from('finance_budgets')
            .select('id, category_id, month, amount')
            .eq('household_id', householdId)
            .eq('month', _date(month));
        return [
          for (final r in rows)
            Budget(
              id: r['id'] as String,
              categoryId: r['category_id'] as String,
              month: DateTime.parse(r['month'] as String),
              cents: Money.centsFrom(r['amount'])!,
            ),
        ];
      });

  @override
  Future<void> setBudget(
    String householdId,
    String categoryId,
    DateTime month,
    int cents,
  ) => _guard(
    () => _client.from('finance_budgets').upsert({
      'household_id': householdId,
      'category_id': categoryId,
      'month': _date(month),
      'amount': _money(cents),
    }, onConflict: 'category_id,month'),
  );

  @override
  Future<void> deleteBudget(String budgetId) =>
      _guard(() => _client.from('finance_budgets').delete().eq('id', budgetId));

  @override
  Future<List<RecurringExpense>> fetchRecurring(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('finance_recurring')
            .select(
              'id, account_id, category_id, name, amount, frequency, next_due_on, is_subscription, active',
            )
            .eq('household_id', householdId)
            .order('next_due_on', ascending: true);
        return rows.map(_recurring).toList();
      });

  @override
  Future<void> addRecurring(String householdId, RecurringExpense d) => _guard(
    () => _client.from('finance_recurring').insert({
      'household_id': householdId,
      'account_id': d.accountId,
      'category_id': d.categoryId,
      'name': d.name.trim(),
      'amount': _money(d.cents),
      'frequency': d.frequency.name,
      'next_due_on': _date(d.nextDueOn),
      'is_subscription': d.isSubscription,
    }),
  );

  @override
  Future<void> updateRecurring(RecurringExpense r) => _guard(
    () => _client
        .from('finance_recurring')
        .update({'next_due_on': _date(r.nextDueOn), 'active': r.active})
        .eq('id', r.id),
  );

  @override
  Future<void> deleteRecurring(String id) =>
      _guard(() => _client.from('finance_recurring').delete().eq('id', id));
}
