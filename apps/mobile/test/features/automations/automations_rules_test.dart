import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/features/automations/domain/automations_rules.dart';
import 'package:vivensia/features/automations/domain/entities/automation.dart';

void main() {
  group('automations_rules', () {
    test('pointsForCleaningEffort escala entre 10 y 30 puntos', () {
      expect(pointsForCleaningEffort(0), 10);
      expect(pointsForCleaningEffort(1), 10);
      expect(pointsForCleaningEffort(2), 20);
      expect(pointsForCleaningEffort(3), 30);
      expect(pointsForCleaningEffort(9), 30);
    });

    test('mergeAutomationRules conserva los cambios sobre las reglas base', () {
      final merged = mergeAutomationRules(const [
        AutomationRule(
          key: AutomationRuleKey.cleaningToPoints,
          enabled: false,
        ),
      ]);
      expect(merged, hasLength(AutomationRuleKey.values.length));
      expect(
        merged
            .firstWhere((r) => r.key == AutomationRuleKey.cleaningToPoints)
            .enabled,
        isFalse,
      );
      expect(
        merged
            .firstWhere((r) => r.key == AutomationRuleKey.maintenanceToPoints)
            .enabled,
        isTrue,
      );
    });

    test('findRunBySource localiza la ejecución para revertir al deshacer', () {
      final runs = [
        AutomationRun(
          id: 'r1',
          householdId: 'h1',
          ruleKey: AutomationRuleKey.cleaningToPoints,
          summary: '+10 pts',
          createdAt: DateTime(2026, 11, 24),
          sourceRefId: 'comp-1',
          targetRefId: 'pt-1',
        ),
      ];
      expect(
        findRunBySource(runs, AutomationRuleKey.cleaningToPoints, 'comp-1')?.id,
        'r1',
      );
      expect(
        findRunBySource(runs, AutomationRuleKey.maintenanceToPoints, 'comp-1'),
        isNull,
      );
    });
  });
}
