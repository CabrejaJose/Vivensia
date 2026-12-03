import '../entities/finance.dart';

enum FinanceFailure implements Exception {
  network,
  forbidden,
  invalidInput,
  unexpected,
}

/// Finanzas del hogar (lo visible para el usuario). Lanzan [FinanceFailure].
abstract interface class FinanceRepository {
  String? get currentUserId;

  Future<List<FinanceAccount>> fetchAccounts(String householdId);
  Future<FinanceAccount> createAccount(FinanceAccount draft);
  Future<void> deleteAccount(String accountId);

  Future<List<FinanceCategory>> fetchCategories(String householdId);
  Future<FinanceCategory> createCategory(
    String householdId,
    CategoryKind kind,
    String name,
  );

  Future<List<FinanceTransaction>> fetchTransactions(String householdId);
  Future<void> addTransaction(FinanceTransaction tx);
  Future<void> deleteTransaction(String transactionId);

  Future<List<Budget>> fetchBudgets(String householdId, DateTime month);
  Future<void> setBudget(
    String householdId,
    String categoryId,
    DateTime month,
    int cents,
  );
  Future<void> deleteBudget(String budgetId);

  Future<List<RecurringExpense>> fetchRecurring(String householdId);
  Future<void> addRecurring(String householdId, RecurringExpense draft);
  Future<void> updateRecurring(RecurringExpense item);
  Future<void> deleteRecurring(String id);
}
