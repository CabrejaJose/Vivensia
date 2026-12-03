import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/features/finances/data/repositories/in_memory_finance_repository.dart';
import 'package:vivensia/features/finances/domain/entities/finance.dart';
import 'package:vivensia/features/finances/domain/repositories/finance_repository.dart';

void main() {
  const h = 'demo-household';
  InMemoryFinanceRepository demo() =>
      InMemoryFinanceRepository.demo(clock: () => DateTime(2026, 12, 3, 9));

  test(
    'no muestra la cuenta personal de otro integrante ni sus movimientos',
    () async {
      final repo = demo();
      final accounts = await repo.fetchAccounts(h);
      expect(accounts.map((a) => a.id), isNot(contains('demo-luis-personal')));
      expect(
        accounts.map((a) => a.id),
        containsAll(['demo-shared', 'demo-personal']),
      );
      final txs = await repo.fetchTransactions(h);
      expect(
        txs.map((t) => t.accountId),
        isNot(contains('demo-luis-personal')),
      );
    },
  );

  test('no permite registrar movimientos en cuentas ajenas ocultas', () async {
    final repo = demo();
    await expectLater(
      repo.addTransaction(
        FinanceTransaction(
          id: 'x',
          householdId: h,
          accountId: 'demo-luis-personal',
          kind: TransactionKind.expense,
          cents: 100,
          occurredOn: DateTime(2026, 12, 3),
        ),
      ),
      throwsA(FinanceFailure.forbidden),
    );
  });

  test('cada hogar recibe sus categorías predeterminadas', () async {
    final repo = demo();
    final cats = await repo.fetchCategories('otro-hogar');
    expect(cats.where((c) => c.systemKey == 'groceries'), hasLength(1));
    expect(cats.where((c) => c.kind == CategoryKind.income), isNotEmpty);
  });

  test('un presupuesto por categoría y mes (se reemplaza)', () async {
    final repo = demo();
    final month = DateTime(2026, 12);
    final cat = (await repo.fetchBudgets(h, month)).first.categoryId;
    await repo.setBudget(h, cat, month, 777);
    final budgets = (await repo.fetchBudgets(
      h,
      month,
    )).where((b) => b.categoryId == cat);
    expect(budgets.single.cents, 777);
  });
}
