import '../../domain/entities/finance.dart';
import '../../domain/finance_rules.dart';
import '../../domain/repositories/finance_repository.dart';

/// Finanzas en memoria: modo demo y pruebas. Aplica la misma privacidad que
/// el servidor (las cuentas personales ajenas y sus datos no se devuelven).
class InMemoryFinanceRepository implements FinanceRepository {
  InMemoryFinanceRepository({
    this.userId = 'demo-user',
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  factory InMemoryFinanceRepository.demo({DateTime Function()? clock}) {
    final repo = InMemoryFinanceRepository(clock: clock);
    const h = 'demo-household';
    repo._seedCategories(h);
    final now = repo._now();
    final month = monthOf(now);
    repo._accounts['demo-shared'] = const FinanceAccount(
      id: 'demo-shared',
      householdId: h,
      name: 'Cuenta de la casa',
      ownerId: 'demo-user',
      currency: 'DOP',
      openingCents: 2500000,
    );
    repo._accounts['demo-personal'] = const FinanceAccount(
      id: 'demo-personal',
      householdId: h,
      name: 'Mi cuenta',
      ownerId: 'demo-user',
      currency: 'DOP',
      isPersonal: true,
      kind: 'card',
      openingCents: 800000,
    );
    // Cuenta personal de otra persona: nunca debe verse.
    repo._accounts['demo-luis-personal'] = const FinanceAccount(
      id: 'demo-luis-personal',
      householdId: h,
      name: 'Cuenta de Luis',
      ownerId: 'demo-luis',
      currency: 'DOP',
      isPersonal: true,
    );
    String cat(String key) =>
        repo._categories.values.firstWhere((c) => c.systemKey == key).id;
    DateTime day(int d) =>
        DateTime(month.year, month.month, d.clamp(1, now.day));
    void tx(
      String id,
      String account,
      TransactionKind kind,
      int cents,
      String category,
      int d, {
      String paidBy = 'demo-user',
      List<Split> splits = const [],
      String? note,
    }) {
      repo._txs[id] = FinanceTransaction(
        id: id,
        householdId: h,
        accountId: account,
        categoryId: category,
        kind: kind,
        cents: cents,
        occurredOn: day(d),
        paidBy: paidBy,
        splits: splits,
        note: note,
      );
    }

    final members = ['demo-user', 'demo-luis', 'demo-sofia'];
    tx(
      'demo-tx-1',
      'demo-personal',
      TransactionKind.income,
      4500000,
      cat('salary'),
      1,
    );
    tx(
      'demo-tx-2',
      'demo-shared',
      TransactionKind.expense,
      450000,
      cat('groceries'),
      2,
      splits: splitEqually(450000, members),
      note: 'Compra semanal',
    );
    tx(
      'demo-tx-3',
      'demo-shared',
      TransactionKind.expense,
      280000,
      cat('utilities'),
      3,
      paidBy: 'demo-luis',
      splits: splitEqually(280000, members),
      note: 'Luz',
    );
    tx(
      'demo-tx-4',
      'demo-personal',
      TransactionKind.expense,
      120000,
      cat('restaurants'),
      3,
    );
    tx(
      'demo-tx-5',
      'demo-shared',
      TransactionKind.expense,
      250000,
      cat('home'),
      1,
      note: 'Internet',
    );
    tx(
      'demo-tx-6',
      'demo-luis-personal',
      TransactionKind.expense,
      99999,
      cat('leisure'),
      2,
      paidBy: 'demo-luis',
    );
    repo._budgets['demo-b1'] = Budget(
      id: 'demo-b1',
      categoryId: cat('groceries'),
      month: month,
      cents: 1500000,
    );
    repo._budgets['demo-b2'] = Budget(
      id: 'demo-b2',
      categoryId: cat('restaurants'),
      month: month,
      cents: 100000,
    );
    repo._recurring['demo-r1'] = RecurringExpense(
      id: 'demo-r1',
      accountId: 'demo-shared',
      categoryId: cat('home'),
      name: 'Internet',
      cents: 250000,
      frequency: RecurringFrequency.monthly,
      nextDueOn: DateTime(month.year, month.month + 1, 1),
    );
    repo._recurring['demo-r2'] = RecurringExpense(
      id: 'demo-r2',
      accountId: 'demo-personal',
      categoryId: cat('subscriptions'),
      name: 'Streaming',
      cents: 65000,
      frequency: RecurringFrequency.monthly,
      nextDueOn: DateTime(month.year, month.month, 20),
      isSubscription: true,
    );
    return repo;
  }

  final String userId;
  final DateTime Function() _now;
  final Map<String, FinanceAccount> _accounts = {};
  final Map<String, FinanceCategory> _categories = {};
  final Map<String, FinanceTransaction> _txs = {};
  final Map<String, Budget> _budgets = {};
  final Map<String, RecurringExpense> _recurring = {};
  final Set<String> _seeded = {};
  int _seq = 0;

  FinanceFailure? nextFailure;

  static const _systemKeys = {
    'groceries': CategoryKind.expense,
    'home': CategoryKind.expense,
    'utilities': CategoryKind.expense,
    'transport': CategoryKind.expense,
    'health': CategoryKind.expense,
    'education': CategoryKind.expense,
    'restaurants': CategoryKind.expense,
    'leisure': CategoryKind.expense,
    'shopping': CategoryKind.expense,
    'subscriptions': CategoryKind.expense,
    'other_expense': CategoryKind.expense,
    'salary': CategoryKind.income,
    'other_income': CategoryKind.income,
  };

  @override
  String? get currentUserId => userId;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  /// Igual que el trigger del servidor: cada hogar nace con sus categorías.
  void _seedCategories(String householdId) {
    if (!_seeded.add(householdId)) return;
    _systemKeys.forEach((key, kind) {
      final id = 'cat-$householdId-$key';
      _categories[id] = FinanceCategory(id: id, kind: kind, systemKey: key);
    });
  }

  bool _visible(FinanceAccount a) => !a.isPersonal || a.ownerId == userId;

  bool _visibleTx(FinanceTransaction t) {
    final a = _accounts[t.accountId];
    return a != null && _visible(a);
  }

  @override
  Future<List<FinanceAccount>> fetchAccounts(String householdId) async {
    _check();
    return _accounts.values
        .where((a) => a.householdId == householdId && _visible(a))
        .toList();
  }

  @override
  Future<FinanceAccount> createAccount(FinanceAccount d) async {
    _check();
    if (d.name.trim().isEmpty || d.name.trim().length > 60) {
      throw FinanceFailure.invalidInput;
    }
    final a = FinanceAccount(
      id: 'account-${++_seq}',
      householdId: d.householdId,
      name: d.name.trim(),
      kind: d.kind,
      isPersonal: d.isPersonal,
      ownerId: userId,
      currency: d.currency,
      openingCents: d.openingCents,
    );
    _accounts[a.id] = a;
    return a;
  }

  @override
  Future<void> deleteAccount(String accountId) async {
    _check();
    final a = _accounts[accountId];
    if (a == null || !_visible(a)) throw FinanceFailure.forbidden;
    _accounts.remove(accountId);
    _txs.removeWhere((_, t) => t.accountId == accountId);
    _recurring.removeWhere((_, r) => r.accountId == accountId);
  }

  @override
  Future<List<FinanceCategory>> fetchCategories(String householdId) async {
    _check();
    _seedCategories(householdId);
    return _categories.entries
        .where(
          (e) =>
              e.key.startsWith('cat-$householdId-') ||
              e.key.startsWith('custom-$householdId-'),
        )
        .map((e) => e.value)
        .toList();
  }

  @override
  Future<FinanceCategory> createCategory(
    String householdId,
    CategoryKind kind,
    String name,
  ) async {
    _check();
    if (name.trim().isEmpty || name.trim().length > 40) {
      throw FinanceFailure.invalidInput;
    }
    final id = 'custom-$householdId-${++_seq}';
    final c = FinanceCategory(id: id, kind: kind, name: name.trim());
    _categories[id] = c;
    return c;
  }

  @override
  Future<List<FinanceTransaction>> fetchTransactions(String householdId) async {
    _check();
    return _txs.values
        .where((t) => t.householdId == householdId && _visibleTx(t))
        .toList()
      ..sort((a, b) => b.occurredOn.compareTo(a.occurredOn));
  }

  @override
  Future<void> addTransaction(FinanceTransaction t) async {
    _check();
    final account = _accounts[t.accountId];
    if (account == null || !_visible(account)) throw FinanceFailure.forbidden;
    if (t.cents <= 0) throw FinanceFailure.invalidInput;
    if (t.splits.isNotEmpty && account.isPersonal) {
      throw FinanceFailure.invalidInput;
    }
    _txs.putIfAbsent(
      t.id,
      () => FinanceTransaction(
        id: t.id,
        householdId: t.householdId,
        accountId: t.accountId,
        categoryId: t.categoryId,
        kind: t.kind,
        cents: t.cents,
        occurredOn: t.occurredOn,
        note: t.note,
        paidBy: t.paidBy ?? userId,
        splits: t.splits,
      ),
    );
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    _check();
    final t = _txs[transactionId];
    if (t == null || !_visibleTx(t)) throw FinanceFailure.forbidden;
    _txs.remove(transactionId);
  }

  @override
  Future<List<Budget>> fetchBudgets(String householdId, DateTime month) async {
    _check();
    final ids = (await fetchCategories(householdId)).map((c) => c.id).toSet();
    return _budgets.values
        .where((b) => ids.contains(b.categoryId) && inMonth(b.month, month))
        .toList();
  }

  @override
  Future<void> setBudget(
    String householdId,
    String categoryId,
    DateTime month,
    int cents,
  ) async {
    _check();
    if (cents <= 0) throw FinanceFailure.invalidInput;
    final existing = _budgets.values
        .where((b) => b.categoryId == categoryId && inMonth(b.month, month))
        .firstOrNull;
    final id = existing?.id ?? 'budget-${++_seq}';
    _budgets[id] = Budget(
      id: id,
      categoryId: categoryId,
      month: monthOf(month),
      cents: cents,
    );
  }

  @override
  Future<void> deleteBudget(String budgetId) async {
    _check();
    _budgets.remove(budgetId);
  }

  @override
  Future<List<RecurringExpense>> fetchRecurring(String householdId) async {
    _check();
    return _recurring.values.where((r) {
      final a = _accounts[r.accountId];
      return a != null && a.householdId == householdId && _visible(a);
    }).toList()..sort((a, b) => a.nextDueOn.compareTo(b.nextDueOn));
  }

  @override
  Future<void> addRecurring(String householdId, RecurringExpense d) async {
    _check();
    final a = _accounts[d.accountId];
    if (a == null || !_visible(a)) throw FinanceFailure.forbidden;
    if (d.cents <= 0 || d.name.trim().isEmpty) {
      throw FinanceFailure.invalidInput;
    }
    final id = 'recurring-${++_seq}';
    _recurring[id] = RecurringExpense(
      id: id,
      accountId: d.accountId,
      categoryId: d.categoryId,
      name: d.name.trim(),
      cents: d.cents,
      frequency: d.frequency,
      nextDueOn: d.nextDueOn,
      isSubscription: d.isSubscription,
    );
  }

  @override
  Future<void> updateRecurring(RecurringExpense r) async {
    _check();
    _recurring[r.id] = r;
  }

  @override
  Future<void> deleteRecurring(String id) async {
    _check();
    _recurring.remove(id);
  }
}
