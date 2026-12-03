import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/features/maintenance/domain/entities/maintenance.dart';
import 'package:vivensia/features/maintenance/domain/maintenance_rules.dart';

void main() {
  final today = DateTime(2026, 11, 24);

  group('addMonths', () {
    test('ajusta al último día del mes', () {
      expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
      expect(addMonths(DateTime(2024, 1, 31), 1), DateTime(2024, 2, 29));
      expect(addMonths(DateTime(2026, 10, 15), 4), DateTime(2027, 2, 15));
    });
  });

  group('nextDueOf y maintenanceStatusOf', () {
    test('sin historial usa firstDueOn', () {
      final t = MaintenanceTask(
        id: '1',
        householdId: 'h',
        title: 'Filtros',
        firstDueOn: DateTime(2026, 11, 29),
        intervalMonths: 3,
      );
      expect(nextDueOf(t), DateTime(2026, 11, 29));
      expect(maintenanceStatusOf(t, today), MaintenanceStatus.dueSoon);
      expect(daysUntilDue(t, today), 5);
    });

    test('recurrente con historial calcula desde lastDoneOn', () {
      final t = MaintenanceTask(
        id: '1',
        householdId: 'h',
        title: 'Aceite',
        firstDueOn: DateTime(2025, 1, 1),
        intervalMonths: 6,
        lastDoneOn: DateTime(2026, 5, 1),
      );
      expect(nextDueOf(t), DateTime(2026, 11, 1));
      expect(maintenanceStatusOf(t, today), MaintenanceStatus.overdue);
      expect(daysUntilDue(t, today), -23);
    });

    test('única ya hecha queda completada y sin próxima fecha', () {
      final t = MaintenanceTask(
        id: '1',
        householdId: 'h',
        title: 'Pintar fachada',
        firstDueOn: DateTime(2026, 10, 1),
        lastDoneOn: DateTime(2026, 10, 5),
      );
      expect(nextDueOf(t), isNull);
      expect(maintenanceStatusOf(t, today), MaintenanceStatus.done);
    });

    test('sortByDue ordena por vencimiento y deja las completadas al final', () {
      final done = MaintenanceTask(
        id: 'done',
        householdId: 'h',
        title: 'Hecha',
        firstDueOn: DateTime(2026, 1, 1),
        lastDoneOn: DateTime(2026, 1, 2),
      );
      final later = MaintenanceTask(
        id: 'later',
        householdId: 'h',
        title: 'Después',
        firstDueOn: DateTime(2026, 12, 20),
      );
      final overdue = MaintenanceTask(
        id: 'over',
        householdId: 'h',
        title: 'Vencida',
        firstDueOn: DateTime(2026, 11, 1),
      );
      expect(
        sortByDue([done, later, overdue]).map((t) => t.id),
        ['over', 'later', 'done'],
      );
      expect(attentionCount([done, later, overdue], today), 1);
    });
  });

  group('warrantyStatusOf y totalCostCents', () {
    test('clasifica garantías correctamente', () {
      HomeAsset withWarranty(DateTime? d) => HomeAsset(
        id: 'a',
        householdId: 'h',
        name: 'Equipo',
        warrantyUntil: d,
      );
      expect(warrantyStatusOf(withWarranty(null), today), WarrantyStatus.none);
      expect(
        warrantyStatusOf(withWarranty(DateTime(2026, 11, 20)), today),
        WarrantyStatus.expired,
      );
      expect(
        warrantyStatusOf(withWarranty(DateTime(2026, 12, 10)), today),
        WarrantyStatus.expiringSoon,
      );
      expect(
        warrantyStatusOf(withWarranty(DateTime(2027, 6, 1)), today),
        WarrantyStatus.active,
      );
    });

    test('suma costes en céntimos ignorando nulos', () {
      final logs = [
        MaintenanceLog(
          id: '1',
          taskId: 't',
          doneOn: today,
          costCents: 6500,
        ),
        MaintenanceLog(id: '2', taskId: 't', doneOn: today),
        MaintenanceLog(
          id: '3',
          taskId: 't',
          doneOn: today,
          costCents: 2490,
        ),
      ];
      expect(totalCostCents(logs), 8990);
    });
  });
}
