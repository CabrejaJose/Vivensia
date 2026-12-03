import 'entities/automation.dart';

/// Puntos otorgados al completar una tarea de limpieza según su esfuerzo (1..3).
int pointsForCleaningEffort(int effort) {
  final clamped = effort < 1 ? 1 : (effort > 3 ? 3 : effort);
  return clamped * 10;
}

/// Puntos otorgados al registrar una revisión de mantenimiento.
const maintenanceCompletionPoints = 20;

/// Reglas por defecto de un hogar nuevo (todas activas).
List<AutomationRule> defaultAutomationRules() => [
  for (final key in AutomationRuleKey.values)
    AutomationRule(key: key, enabled: true),
];

/// Combina las reglas guardadas con las predeterminadas manteniendo orden fijo.
List<AutomationRule> mergeAutomationRules(Iterable<AutomationRule> stored) {
  final map = {for (final r in stored) r.key: r.enabled};
  return [
    for (final key in AutomationRuleKey.values)
      AutomationRule(key: key, enabled: map[key] ?? true),
  ];
}

/// Busca el registro asociado a un `sourceRefId` (para revertir al deshacer).
AutomationRun? findRunBySource(
  Iterable<AutomationRun> runs,
  AutomationRuleKey key,
  String sourceRefId,
) {
  for (final r in runs) {
    if (r.ruleKey == key && r.sourceRefId == sourceRefId) return r;
  }
  return null;
}
