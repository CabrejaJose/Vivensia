import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/features/automations/application/automations_providers.dart';
import 'package:vivensia/features/automations/data/repositories/in_memory_automations_repository.dart';
import 'package:vivensia/features/automations/domain/entities/automation.dart';
import 'package:vivensia/features/automations/presentation/screens/automations_screen.dart';
import 'package:vivensia/features/calendar/application/calendar_providers.dart';
import 'package:vivensia/features/calendar/data/repositories/in_memory_calendar_repository.dart';
import 'package:vivensia/features/cleaning/application/cleaning_providers.dart';
import 'package:vivensia/features/cleaning/data/repositories/in_memory_cleaning_repository.dart';
import 'package:vivensia/features/gamification/application/gamification_providers.dart';
import 'package:vivensia/features/gamification/data/repositories/in_memory_gamification_repository.dart';
import 'package:vivensia/features/maintenance/application/maintenance_providers.dart';
import 'package:vivensia/features/maintenance/data/repositories/in_memory_maintenance_repository.dart';
import 'package:vivensia/features/settings/presentation/screens/settings_screen.dart';
import 'package:vivensia/features/shopping/application/shopping_providers.dart';
import 'package:vivensia/features/shopping/data/repositories/in_memory_shopping_repository.dart';

import '../../helpers/pump_app.dart';

const _h = 'demo-household';

void main() {
  group('Automatizaciones', () {
    testWidgets('desde Configuración abre Automatizaciones y repone despensa', (
      tester,
    ) async {
      final automations = InMemoryAutomationsRepository.demo(
        clock: () => fixedMorning,
      );
      final shopping = InMemoryShoppingRepository.demo(
        clock: () => fixedMorning,
      );
      await pumpVivensiaApp(
        tester,
        size: const Size(420, 1400),
        overrides: [
          automationsRepositoryProvider.overrideWithValue(automations),
          shoppingRepositoryProvider.overrideWithValue(shopping),
        ],
      );
      containerOf(tester).read(appRouterProvider).go(AppRoutes.settings);
      await settle(tester);

      await tapInScreen<SettingsScreen>(tester, 'Automatizaciones');
      expect(find.byType(AutomationsScreen), findsOneWidget);
      expect(find.text('Limpieza → Puntos'), findsOneWidget);

      await tapInScreen<AutomationsScreen>(tester, 'Reponer despensa ahora');
      expect(find.text('Añadido a «Supermercado»'), findsOneWidget);
      final items = await shopping.watchItems('demo-list').first;
      expect(items.map((i) => i.name), contains('Arroz'));
    });

    testWidgets(
      'completar limpieza suma puntos y deshacer los revierte si está activa',
      (tester) async {
        final automations = InMemoryAutomationsRepository.demo(
          clock: () => fixedMorning,
        );
        final cleaning = InMemoryCleaningRepository.demo(
          clock: () => fixedMorning,
        );
        final gamification = InMemoryGamificationRepository.demo(
          clock: () => fixedMorning,
        );
        await pumpVivensiaApp(
          tester,
          size: const Size(420, 1200),
          overrides: [
            automationsRepositoryProvider.overrideWithValue(automations),
            cleaningRepositoryProvider.overrideWithValue(cleaning),
            gamificationRepositoryProvider.overrideWithValue(gamification),
          ],
        );

        final c = containerOf(tester);
        final initialPts = (await gamification.fetchPoints(_h)).length;
        final task = (await cleaning.fetchTasks(_h)).firstWhere(
          (t) => t.id == 't3',
        ); // effort 3 → 30 pts
        final compId = await c.read(cleaningActionsProvider).complete(task);
        await settle(tester);

        var pts = await gamification.fetchPoints(_h);
        expect(pts, hasLength(initialPts + 1));
        expect(
          pts.any((p) => p.points == 30 && p.note == task.name),
          isTrue,
        );

        // Deshacer revierte los puntos otorgados automáticamente.
        await c.read(cleaningActionsProvider).undo(compId);
        await settle(tester);
        pts = await gamification.fetchPoints(_h);
        expect(pts, hasLength(initialPts));

        // Al desactivar la regla, ya no suma puntos.
        await c
            .read(automationsActionsProvider)
            .toggleRule(AutomationRuleKey.cleaningToPoints, false);
        await c.read(cleaningActionsProvider).complete(task);
        await settle(tester);
        expect(await gamification.fetchPoints(_h), hasLength(initialPts));
      },
    );

    testWidgets(
      'mantenimiento crea evento en Agenda y al registrar suma puntos',
      (tester) async {
        final automations = InMemoryAutomationsRepository.demo(
          clock: () => fixedMorning,
        );
        final maintenance = InMemoryMaintenanceRepository.demo(
          clock: () => fixedMorning,
        );
        final calendar = InMemoryCalendarRepository.demo(
          clock: () => fixedMorning,
        );
        final gamification = InMemoryGamificationRepository.demo(
          clock: () => fixedMorning,
        );
        await pumpVivensiaApp(
          tester,
          size: const Size(420, 1200),
          overrides: [
            automationsRepositoryProvider.overrideWithValue(automations),
            maintenanceRepositoryProvider.overrideWithValue(maintenance),
            calendarRepositoryProvider.overrideWithValue(calendar),
            gamificationRepositoryProvider.overrideWithValue(gamification),
          ],
        );

        final c = containerOf(tester);
        final initialPts = (await gamification.fetchPoints(_h)).length;
        final taskId = await c.read(maintenanceActionsProvider).saveTask(
              title: 'Cambiar batería',
              intervalMonths: 24,
              firstDueOn: DateTime(2026, 12, 1),
            );
        await settle(tester);

        final events = await calendar.fetchEvents(_h);
        expect(events.map((e) => e.title), contains('Cambiar batería'));

        final logId = await c.read(maintenanceActionsProvider).logDone(
              taskId: taskId,
              doneOn: DateTime(2026, 11, 24),
            );
        await settle(tester);
        expect(await gamification.fetchPoints(_h), hasLength(initialPts + 1));

        await c
            .read(maintenanceActionsProvider)
            .deleteLog(taskId: taskId, logId: logId);
        await settle(tester);
        expect(await gamification.fetchPoints(_h), hasLength(initialPts));
      },
    );
  });
}
