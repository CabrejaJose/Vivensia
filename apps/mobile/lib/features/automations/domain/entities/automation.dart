enum AutomationRuleKey {
  cleaningToPoints('cleaning_to_points'),
  maintenanceToPoints('maintenance_to_points'),
  maintenanceToCalendar('maintenance_to_calendar'),
  pantryLowToShopping('pantry_low_to_shopping');

  const AutomationRuleKey(this.dbKey);

  final String dbKey;

  static AutomationRuleKey? fromDbKey(String? raw) {
    for (final k in values) {
      if (k.dbKey == raw) return k;
    }
    return null;
  }
}

class AutomationRule {
  const AutomationRule({required this.key, required this.enabled});

  final AutomationRuleKey key;
  final bool enabled;

  AutomationRule copyWith({bool? enabled}) =>
      AutomationRule(key: key, enabled: enabled ?? this.enabled);
}

class AutomationRun {
  const AutomationRun({
    required this.id,
    required this.householdId,
    required this.ruleKey,
    required this.summary,
    required this.createdAt,
    this.sourceRefId,
    this.targetRefId,
  });

  final String id;
  final String householdId;
  final AutomationRuleKey ruleKey;
  final String summary;
  final DateTime createdAt;
  final String? sourceRefId;
  final String? targetRefId;
}
