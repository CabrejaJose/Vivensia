import '../entities/automation.dart';

enum AutomationsFailure implements Exception {
  network,
  forbidden,
  invalidInput,
  unexpected,
}

/// Reglas e historial de automatizaciones entre módulos. Lanzan [AutomationsFailure].
abstract interface class AutomationsRepository {
  Future<List<AutomationRule>> fetchRules(String householdId);
  Future<void> setRuleEnabled(
    String householdId,
    AutomationRuleKey key,
    bool enabled,
  );

  Future<List<AutomationRun>> fetchRuns(String householdId);
  Future<void> recordRun(AutomationRun run);
  Future<void> deleteRun(String runId);
}
