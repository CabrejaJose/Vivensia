/// Tipos de cuenta.
const accountKinds = ['cash', 'bank', 'card', 'savings', 'other'];

class FinanceAccount {
  const FinanceAccount({
    required this.id,
    required this.householdId,
    required this.name,
    required this.ownerId,
    required this.currency,
    this.kind = 'bank',
    this.isPersonal = false,
    this.openingCents = 0,
    this.archived = false,
  });

  final String id;
  final String householdId;
  final String name;
  final String kind;

  /// Personal: solo la ve su dueño. Compartida: todo el hogar.
  final bool isPersonal;
  final String ownerId;
  final String currency;
  final int openingCents;
  final bool archived;
}

enum CategoryKind { expense, income }

class FinanceCategory {
  const FinanceCategory({
    required this.id,
    required this.kind,
    this.systemKey,
    this.name,
    this.icon,
  });

  final String id;
  final CategoryKind kind;

  /// Categoría del sistema (la app traduce su nombre).
  final String? systemKey;

  /// Nombre de una categoría propia.
  final String? name;
  final String? icon;
}

enum TransactionKind { expense, income, settlement }

class Split {
  const Split(this.userId, this.cents);

  final String userId;
  final int cents;
}

class FinanceTransaction {
  const FinanceTransaction({
    required this.id,
    required this.householdId,
    required this.accountId,
    required this.kind,
    required this.cents,
    required this.occurredOn,
    this.categoryId,
    this.note,
    this.paidBy,
    this.splits = const [],
  });

  final String id;
  final String householdId;
  final String accountId;
  final String? categoryId;
  final TransactionKind kind;

  /// Importe positivo en céntimos.
  final int cents;

  /// Fecha (sin hora relevante).
  final DateTime occurredOn;
  final String? note;
  final String? paidBy;
  final List<Split> splits;
}

class Budget {
  const Budget({
    required this.id,
    required this.categoryId,
    required this.month,
    required this.cents,
  });

  final String id;
  final String categoryId;

  /// Primer día del mes.
  final DateTime month;
  final int cents;
}

enum RecurringFrequency { weekly, monthly, yearly }

class RecurringExpense {
  const RecurringExpense({
    required this.id,
    required this.accountId,
    required this.name,
    required this.cents,
    required this.frequency,
    required this.nextDueOn,
    this.categoryId,
    this.isSubscription = false,
    this.active = true,
  });

  final String id;
  final String accountId;
  final String? categoryId;
  final String name;
  final int cents;
  final RecurringFrequency frequency;
  final DateTime nextDueOn;
  final bool isSubscription;
  final bool active;

  RecurringExpense copyWith({DateTime? nextDueOn, bool? active}) =>
      RecurringExpense(
        id: id,
        accountId: accountId,
        categoryId: categoryId,
        name: name,
        cents: cents,
        frequency: frequency,
        nextDueOn: nextDueOn ?? this.nextDueOn,
        isSubscription: isSubscription,
        active: active ?? this.active,
      );
}
