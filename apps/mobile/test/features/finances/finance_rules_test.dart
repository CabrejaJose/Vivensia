import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/features/finances/domain/entities/finance.dart';
import 'package:vivensia/features/finances/domain/finance_rules.dart';

FinanceTransaction tx(
  TransactionKind kind,
  int cents, {
  DateTime? on,
  String? category,
  String account = 'a',
  String? paidBy,
  List<Split> splits = const [],
}) => FinanceTransaction(
  id: '$kind$cents$on',
  householdId: 'h',
  accountId: account,
  categoryId: category,
  kind: kind,
  cents: cents,
  occurredOn: on ?? DateTime(2026, 12, 2),
  paidBy: paidBy,
  splits: splits,
);

void main() {
  final dec = DateTime(2026, 12);

  test('splitEqually no pierde céntimos: 100 entre 3 → 34, 33, 33', () {
    final s = splitEqually(100, ['a', 'b', 'c']);
    expect(s.map((x) => x.cents), [34, 33, 33]);
    expect(splitEqually(100, const []), isEmpty);
  });

  test('monthSummary ignora otros meses y las liquidaciones', () {
    final s = monthSummary([
      tx(TransactionKind.income, 5000),
      tx(TransactionKind.expense, 1200),
      tx(TransactionKind.settlement, 999),
      tx(TransactionKind.expense, 700, on: DateTime(2026, 11, 30)),
    ], dec);
    expect(s.incomeCents, 5000);
    expect(s.expenseCents, 1200);
    expect(s.balanceCents, 3800);
  });

  test('spentByCategory ordena de mayor a menor', () {
    final m = spentByCategory([
      tx(TransactionKind.expense, 100, category: 'x'),
      tx(TransactionKind.expense, 500, category: 'y'),
      tx(TransactionKind.expense, 50, category: 'x'),
      tx(TransactionKind.income, 9999, category: 'z'),
    ], dec);
    expect(m.keys, ['y', 'x']);
    expect(m['x'], 150);
  });

  test('accountBalanceCents parte del saldo inicial', () {
    const acc = FinanceAccount(
      id: 'a',
      householdId: 'h',
      name: 'Casa',
      kind: 'bank',
      isPersonal: false,
      ownerId: 'u',
      currency: 'DOP',
      openingCents: 1000,
    );
    expect(
      accountBalanceCents(acc, [
        tx(TransactionKind.income, 500),
        tx(TransactionKind.expense, 200),
        tx(TransactionKind.expense, 50, account: 'otra'),
      ]),
      1300,
    );
  });

  test('saldos entre integrantes y pagos sugeridos suman cero', () {
    final balances = memberBalances([
      tx(
        TransactionKind.expense,
        300,
        paidBy: 'ana',
        splits: splitEqually(300, ['ana', 'luis', 'sofia']),
      ),
      tx(
        TransactionKind.expense,
        90,
        paidBy: 'luis',
        splits: splitEqually(90, ['ana', 'luis', 'sofia']),
      ),
    ]);
    expect(balances, {'ana': 170, 'luis': -40, 'sofia': -130});
    final s = suggestSettlements(balances);
    expect(s.map((x) => (x.fromUserId, x.toUserId, x.cents)), [
      ('sofia', 'ana', 130),
      ('luis', 'ana', 40),
    ]);

    // Liquidar deja a todos a mano.
    final after = memberBalances([
      tx(
        TransactionKind.expense,
        300,
        paidBy: 'ana',
        splits: splitEqually(300, ['ana', 'luis', 'sofia']),
      ),
      tx(
        TransactionKind.expense,
        90,
        paidBy: 'luis',
        splits: splitEqually(90, ['ana', 'luis', 'sofia']),
      ),
      for (final x in s)
        tx(
          TransactionKind.settlement,
          x.cents,
          paidBy: x.fromUserId,
          splits: [Split(x.toUserId, x.cents)],
        ),
    ]);
    expect(after, isEmpty);
  });

  test('advanceDueDate respeta el fin de mes y la frecuencia', () {
    expect(
      advanceDueDate(DateTime(2027, 1, 31), RecurringFrequency.monthly),
      DateTime(2027, 2, 28),
    );
    expect(
      advanceDueDate(DateTime(2026, 12, 28), RecurringFrequency.weekly),
      DateTime(2027, 1, 4),
    );
    expect(
      advanceDueDate(DateTime(2028, 2, 29), RecurringFrequency.yearly),
      DateTime(2029, 2, 28),
    );
  });

  test('monthlyEquivalentCents y budgetUsage', () {
    RecurringExpense r(RecurringFrequency f, int c) => RecurringExpense(
      id: 'r',
      accountId: 'a',
      name: 'x',
      cents: c,
      frequency: f,
      nextDueOn: DateTime(2026, 12),
    );
    expect(monthlyEquivalentCents(r(RecurringFrequency.monthly, 1000)), 1000);
    expect(monthlyEquivalentCents(r(RecurringFrequency.yearly, 12000)), 1000);
    expect(monthlyEquivalentCents(r(RecurringFrequency.weekly, 1200)), 5200);
    expect(budgetUsage(50, 100), 0.5);
    expect(budgetUsage(150, 100), 1.5);
  });
}
