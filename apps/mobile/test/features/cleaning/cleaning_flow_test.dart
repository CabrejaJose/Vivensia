import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/design_system/design_system.dart';
import 'package:vivensia/features/cleaning/application/cleaning_providers.dart';
import 'package:vivensia/features/cleaning/data/repositories/in_memory_cleaning_repository.dart';

import '../../helpers/pump_app.dart';

Future<void> openTasks(
  WidgetTester tester, {
  InMemoryCleaningRepository? repo,
}) async {
  await pumpVivensiaApp(
    tester,
    size: const Size(420, 1400),
    overrides: [
      if (repo != null) cleaningRepositoryProvider.overrideWithValue(repo),
    ],
  );
  containerOf(tester).read(appRouterProvider).go(AppRoutes.tasks);
  await settle(tester);
}

void main() {
  group('Tareas (modo demo)', () {
    testWidgets('muestra el resumen, las urgentes y las habitaciones', (
      tester,
    ) async {
      await openTasks(
        tester,
        repo: InMemoryCleaningRepository.demo(clock: () => fixedMorning),
      );
      expect(find.text('Limpieza del hogar'), findsOneWidget);
      expect(find.text('Para hoy'), findsOneWidget);
      expect(find.text('Limpiar el inodoro'), findsOneWidget);
      expect(find.text('Toca hoy'), findsWidgets);
      expect(find.text('Cocina'), findsWidgets);
      expect(find.text('Próximamente'), findsNothing);
    });

    testWidgets('completar una tarea la marca y permite deshacer', (
      tester,
    ) async {
      final repo = InMemoryCleaningRepository.demo(clock: () => fixedMorning);
      await openTasks(tester, repo: repo);
      final tile = find
          .ancestor(
            of: find.text('Limpiar el inodoro'),
            matching: find.byType(InkWell),
          )
          .first;
      await tester.tap(
        find.descendant(
          of: tile,
          matching: find.byTooltip('Marcar como hecha'),
        ),
      );
      await settle(tester);
      expect(find.text('«Limpiar el inodoro» hecha'), findsOneWidget);
      expect(await repo.fetchHistory('demo-household'), hasLength(1));

      await tester.tap(find.text('Deshacer'));
      await settle(tester);
      expect(await repo.fetchHistory('demo-household'), isEmpty);
    });

    testWidgets('crear una habitación y una tarea', (tester) async {
      final repo = InMemoryCleaningRepository(memberOrder: const {});
      await openTasks(tester, repo: repo);
      expect(find.text('Empieza por una habitación'), findsOneWidget);

      await tester.tap(find.widgetWithText(VivButton, 'Nueva habitación'));
      await settle(tester);
      await tester.tap(find.text('Baño').last);
      await settle(tester);
      await tester.tap(find.widgetWithText(VivButton, 'Guardar'));
      await settle(tester);
      expect((await repo.fetchRooms('demo-household')).single.name, 'Baño');

      await tester.tap(find.text('Añadir'));
      await settle(tester);
      await tester.tap(find.text('Nueva tarea'));
      await settle(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tarea'),
        'Limpiar espejo',
      );
      await tester.tap(find.text('Cada día'));
      await settle(tester);
      await tester.ensureVisible(find.widgetWithText(VivButton, 'Guardar'));
      await tester.tap(find.widgetWithText(VivButton, 'Guardar'));
      await settle(tester);
      final task = (await repo.fetchTasks('demo-household')).single;
      expect(task.name, 'Limpiar espejo');
      expect(task.frequencyDays, 1);
      expect(find.text('Limpiar espejo'), findsOneWidget);
    });

    testWidgets('la tarea exige nombre', (tester) async {
      await openTasks(
        tester,
        repo: InMemoryCleaningRepository.demo(clock: () => fixedMorning),
      );
      await tester.tap(find.text('Añadir'));
      await settle(tester);
      await tester.tap(find.text('Nueva tarea'));
      await settle(tester);
      await tester.ensureVisible(find.widgetWithText(VivButton, 'Guardar'));
      await tester.tap(find.widgetWithText(VivButton, 'Guardar'));
      await settle(tester);
      expect(find.text('Escribe un nombre'), findsOneWidget);
    });

    testWidgets('detalle de habitación y eliminarla', (tester) async {
      final repo = InMemoryCleaningRepository.demo(clock: () => fixedMorning);
      await openTasks(tester, repo: repo);
      await tester.ensureVisible(find.text('Dormitorio'));
      await tester.tap(find.text('Dormitorio'));
      await settle(tester);
      expect(find.text('Cambiar las sábanas'), findsOneWidget);
      await tester.tap(find.byTooltip('Eliminar habitación'));
      await settle(tester);
      expect(find.text('¿Eliminar Dormitorio?'), findsOneWidget);
      await tester.tap(find.widgetWithText(VivButton, 'Eliminar'));
      await settle(tester);
      expect(
        (await repo.fetchRooms('demo-household')).map((r) => r.name),
        isNot(contains('Dormitorio')),
      );
    });

    testWidgets('historial muestra quién completó', (tester) async {
      final repo = InMemoryCleaningRepository.demo(clock: () => fixedMorning);
      await openTasks(tester, repo: repo);
      await tester.tap(find.byTooltip('Historial'));
      await settle(tester);
      expect(find.text('Aún no hay tareas completadas.'), findsOneWidget);
    });
  });
}
