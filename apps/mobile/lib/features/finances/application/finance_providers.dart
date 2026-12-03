import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/ids.dart';
import '../../households/application/household_providers.dart';
import '../data/repositories/in_memory_finance_repository.dart';
import '../domain/entities/finance.dart';
import '../domain/finance_rules.dart';
import '../domain/repositories/finance_repository.dart';

final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => InMemoryFinanceRepository.demo(clock: ref.read(clockProvider)),
);

/// Mes que se está consultando (por defecto, el actual).
class SelectedMonthController extends Notifier<DateTime> {
  @override
  DateTime build() => monthOf(ref.read(clockProvider)());

  void previous() => state = DateTime(state.year, state.month - 1);
  void next() => state = DateTime(state.year, state.month + 1);
}

final selectedMonthProvider =
    NotifierProvider<SelectedMonthController, DateTime>(
      SelectedMonthController.new,
    );

/// Todo lo financiero visible del hogar activo.
class FinanceData {
  const FinanceData({
    required this.accounts,
    required this.categories,
    required this.transactions,
    required this.recurring,
  });

  final List<FinanceAccount> accounts;
  final List<FinanceCategory> categories;
  final List<FinanceTransaction> transactions;
  final List<RecurringExpense> recurring;

  FinanceAccount? account(String id) =>
      accounts.where((a) => a.id == id).firstOrNull;
  FinanceCategory? category(String? id) =>
      id == null ? null : categories.where((c) => c.id == id).firstOrNull;
}

final financeDataProvider = FutureProvider<FinanceData?>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return null;
  final repo = ref.watch(financeRepositoryProvider);
  final results = await Future.wait<Object>([
    repo.fetchAccounts(household.id),
    repo.fetchCategories(household.id),
    repo.fetchTransactions(household.id),
    repo.fetchRecurring(household.id),
  ]);
  return FinanceData(
    accounts: results[0] as List<FinanceAccount>,
    categories: results[1] as List<FinanceCategory>,
    transactions: results[2] as List<FinanceTransaction>,
    recurring: results[3] as List<RecurringExpense>,
  );
}, retry: (retryCount, error) => null);

final monthBudgetsProvider = FutureProvider<List<Budget>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  final month = ref.watch(selectedMonthProvider);
  return ref.watch(financeRepositoryProvider).fetchBudgets(household.id, month);
}, retry: (retryCount, error) => null);

/// Casos de uso de finanzas. Lanzan [FinanceFailure].
class FinanceActions {
  FinanceActions(this._ref);

  final Ref _ref;

  FinanceRepository get _repo => _ref.read(financeRepositoryProvider);

  String get _householdId {
    final h = _ref.read(activeHouseholdProvider);
    if (h == null) throw FinanceFailure.forbidden;
    return h.id;
  }

  void _refresh() {
    _ref
      ..invalidate(financeDataProvider)
      ..invalidate(monthBudgetsProvider);
  }

  Future<void> addTransaction({
    required String accountId,
    required TransactionKind kind,
    required int cents,
    required DateTime date,
    String? categoryId,
    String? note,
    List<String> splitAmong = const [],
    String? paidBy,
  }) async {
    await _repo.addTransaction(
      FinanceTransaction(
        id: newUuid(),
        householdId: _householdId,
        accountId: accountId,
        categoryId: categoryId,
        kind: kind,
        cents: cents,
        occurredOn: DateTime(date.year, date.month, date.day),
        note: note?.trim().isEmpty ?? true ? null : note!.trim(),
        paidBy: paidBy,
        splits: splitAmong.isEmpty ? const [] : splitEqually(cents, splitAmong),
      ),
    );
    _refresh();
  }

  /// Registra un pago entre integrantes para saldar una deuda.
  Future<void> settle(SettlementSuggestion s, String accountId) async {
    await _repo.addTransaction(
      FinanceTransaction(
        id: newUuid(),
        householdId: _householdId,
        accountId: accountId,
        kind: TransactionKind.settlement,
        cents: s.cents,
        occurredOn: _ref.read(clockProvider)(),
        paidBy: s.fromUserId,
        splits: [Split(s.toUserId, s.cents)],
      ),
    );
    _refresh();
  }

  Future<void> deleteTransaction(String id) async {
    await _repo.deleteTransaction(id);
    _refresh();
  }

  Future<void> createAccount({
    required String name,
    required String kind,
    required bool personal,
    required int openingCents,
  }) async {
    final household = _ref.read(activeHouseholdProvider)!;
    await _repo.createAccount(
      FinanceAccount(
        id: '',
        householdId: household.id,
        name: name,
        kind: kind,
        isPersonal: personal,
        ownerId: _repo.currentUserId ?? '',
        currency: household.currencyCode,
        openingCents: openingCents,
      ),
    );
    _refresh();
  }

  Future<void> deleteAccount(String id) async {
    await _repo.deleteAccount(id);
    _refresh();
  }

  Future<void> setBudget(String categoryId, int cents) async {
    await _repo.setBudget(
      _householdId,
      categoryId,
      _ref.read(selectedMonthProvider),
      cents,
    );
    _refresh();
  }

  Future<void> deleteBudget(String id) async {
    await _repo.deleteBudget(id);
    _refresh();
  }

  Future<void> addRecurring(RecurringExpense draft) async {
    await _repo.addRecurring(_householdId, draft);
    _refresh();
  }

  /// Registra el pago de un gasto recurrente y avanza su vencimiento.
  Future<void> payRecurring(RecurringExpense r) async {
    await addTransaction(
      accountId: r.accountId,
      kind: TransactionKind.expense,
      cents: r.cents,
      date: _ref.read(clockProvider)(),
      categoryId: r.categoryId,
      note: r.name,
    );
    await _repo.updateRecurring(
      r.copyWith(nextDueOn: advanceDueDate(r.nextDueOn, r.frequency)),
    );
    _refresh();
  }

  Future<void> deleteRecurring(String id) async {
    await _repo.deleteRecurring(id);
    _refresh();
  }
}

final financeActionsProvider = Provider<FinanceActions>(FinanceActions.new);
