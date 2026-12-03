import '../../domain/automations_rules.dart';
import '../../domain/entities/automation.dart';
import '../../domain/repositories/automations_repository.dart';

/// Automatizaciones en memoria: modo demostración y pruebas.
class InMemoryAutomationsRepository implements AutomationsRepository {
  InMemoryAutomationsRepository();

  factory InMemoryAutomationsRepository.demo({DateTime Function()? clock}) {
    final repo = InMemoryAutomationsRepository();
    final now = (clock ?? DateTime.now)();
    const h = 'demo-household';
    for (final rule in defaultAutomationRules()) {
      repo._rules[(h, rule.key)] = rule.enabled;
    }
    repo._runs['demo-auto-1'] = AutomationRun(
      id: 'demo-auto-1',
      householdId: h,
      ruleKey: AutomationRuleKey.cleaningToPoints,
      summary: '+10 pts · Fregar los platos',
      createdAt: now.subtract(const Duration(hours: 3)),
      sourceRefId: 'demo-comp-1',
      targetRefId: 'demo-g-1',
    );
    return repo;
  }

  final Map<(String, AutomationRuleKey), bool> _rules = {};
  final Map<String, AutomationRun> _runs = {};

  AutomationsFailure? nextFailure;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  @override
  Future<List<AutomationRule>> fetchRules(String householdId) async {
    _check();
    final stored = [
      for (final entry in _rules.entries)
        if (entry.key.$1 == householdId)
          AutomationRule(key: entry.key.$2, enabled: entry.value),
    ];
    return mergeAutomationRules(stored);
  }

  @override
  Future<void> setRuleEnabled(
    String householdId,
    AutomationRuleKey key,
    bool enabled,
  ) async {
    _check();
    _rules[(householdId, key)] = enabled;
  }

  @override
  Future<List<AutomationRun>> fetchRuns(String householdId) async {
    _check();
    return _runs.values.where((r) => r.householdId == householdId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> recordRun(AutomationRun run) async {
    _check();
    if (run.summary.trim().isEmpty) throw AutomationsFailure.invalidInput;
    _runs[run.id] = run;
  }

  @override
  Future<void> deleteRun(String runId) async {
    _check();
    _runs.remove(runId);
  }
}
