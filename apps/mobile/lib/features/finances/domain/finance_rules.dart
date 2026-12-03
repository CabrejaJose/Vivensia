import 'entities/finance.dart';

DateTime monthOf(DateTime d) => DateTime(d.year, d.month);

bool inMonth(DateTime date, DateTime month) =>
    date.year == month.year && date.month == month.month;

class MonthSummary {
  const MonthSummary({required this.incomeCents, required this.expenseCents});

  final int incomeCents;
  final int expenseCents;

  int get balanceCents => incomeCents - expenseCents;
}

/// Ingresos y gastos del mes (las liquidaciones entre integrantes no cuentan
/// como gasto: son movimientos de dinero dentro del hogar).
MonthSummary monthSummary(Iterable<FinanceTransaction> txs, DateTime month) {
  var income = 0;
  var expense = 0;
  for (final t in txs.where((t) => inMonth(t.occurredOn, month))) {
    if (t.kind == TransactionKind.income) income += t.cents;
    if (t.kind == TransactionKind.expense) expense += t.cents;
  }
  return MonthSummary(incomeCents: income, expenseCents: expense);
}

/// Gasto del mes por categoría (id → céntimos), de mayor a menor.
Map<String?, int> spentByCategory(
  Iterable<FinanceTransaction> txs,
  DateTime month,
) {
  final totals = <String?, int>{};
  for (final t in txs.where(
    (t) => t.kind == TransactionKind.expense && inMonth(t.occurredOn, month),
  )) {
    totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.cents;
  }
  final entries = totals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return Map.fromEntries(entries);
}

/// Saldo actual de una cuenta.
int accountBalanceCents(
  FinanceAccount account,
  Iterable<FinanceTransaction> txs,
) {
  var balance = account.openingCents;
  for (final t in txs.where((t) => t.accountId == account.id)) {
    balance += t.kind == TransactionKind.income ? t.cents : -t.cents;
  }
  return balance;
}

/// Reparte un importe a partes iguales sin perder céntimos: el resto se
/// asigna a los primeros (100 entre 3 → 34, 33, 33).
List<Split> splitEqually(int cents, List<String> userIds) {
  if (userIds.isEmpty) return const [];
  final base = cents ~/ userIds.length;
  final remainder = cents % userIds.length;
  return [
    for (var i = 0; i < userIds.length; i++)
      Split(userIds[i], base + (i < remainder ? 1 : 0)),
  ];
}

/// Saldo neto entre integrantes (positivo = le deben; negativo = debe).
/// Quien paga un movimiento dividido suma el total; cada participante
/// resta su parte. Las liquidaciones usan la misma regla.
Map<String, int> memberBalances(Iterable<FinanceTransaction> txs) {
  final net = <String, int>{};
  for (final t in txs.where((t) => t.splits.isNotEmpty && t.paidBy != null)) {
    net[t.paidBy!] =
        (net[t.paidBy!] ?? 0) + t.splits.fold(0, (s, x) => s + x.cents);
    for (final s in t.splits) {
      net[s.userId] = (net[s.userId] ?? 0) - s.cents;
    }
  }
  net.removeWhere((_, v) => v == 0);
  return net;
}

class SettlementSuggestion {
  const SettlementSuggestion(this.fromUserId, this.toUserId, this.cents);

  final String fromUserId;
  final String toUserId;
  final int cents;
}

/// Propuesta mínima de pagos para quedar a mano (algoritmo voraz).
List<SettlementSuggestion> suggestSettlements(Map<String, int> balances) {
  final debtors =
      balances.entries
          .where((e) => e.value < 0)
          .map((e) => [e.key, -e.value])
          .toList()
        ..sort((a, b) => (b[1] as int).compareTo(a[1] as int));
  final creditors =
      balances.entries
          .where((e) => e.value > 0)
          .map((e) => [e.key, e.value])
          .toList()
        ..sort((a, b) => (b[1] as int).compareTo(a[1] as int));
  final result = <SettlementSuggestion>[];
  var i = 0;
  var j = 0;
  while (i < debtors.length && j < creditors.length) {
    final pay = (debtors[i][1] as int) < (creditors[j][1] as int)
        ? debtors[i][1] as int
        : creditors[j][1] as int;
    result.add(
      SettlementSuggestion(
        debtors[i][0] as String,
        creditors[j][0] as String,
        pay,
      ),
    );
    debtors[i][1] = (debtors[i][1] as int) - pay;
    creditors[j][1] = (creditors[j][1] as int) - pay;
    if (debtors[i][1] == 0) i++;
    if (creditors[j][1] == 0) j++;
  }
  return result;
}

/// Coste mensual equivalente de un gasto recurrente (céntimos).
int monthlyEquivalentCents(RecurringExpense r) => switch (r.frequency) {
  RecurringFrequency.weekly => (r.cents * 52 / 12).round(),
  RecurringFrequency.monthly => r.cents,
  RecurringFrequency.yearly => (r.cents / 12).round(),
};

/// Siguiente vencimiento tras pagar (respeta fin de mes: 31 ene → 28/29 feb).
DateTime advanceDueDate(DateTime from, RecurringFrequency f) {
  switch (f) {
    case RecurringFrequency.weekly:
      return from.add(const Duration(days: 7));
    case RecurringFrequency.monthly:
      final next = DateTime(from.year, from.month + 1);
      final lastDay = DateTime(next.year, next.month + 1, 0).day;
      return DateTime(
        next.year,
        next.month,
        from.day > lastDay ? lastDay : from.day,
      );
    case RecurringFrequency.yearly:
      final lastDay = DateTime(from.year + 1, from.month + 1, 0).day;
      return DateTime(
        from.year + 1,
        from.month,
        from.day > lastDay ? lastDay : from.day,
      );
  }
}

/// Uso de un presupuesto (0–∞; >1 = excedido).
double budgetUsage(int spentCents, int budgetCents) =>
    budgetCents <= 0 ? 0 : spentCents / budgetCents;
