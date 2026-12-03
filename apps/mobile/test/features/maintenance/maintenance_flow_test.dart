import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/features/maintenance/application/maintenance_providers.dart';
import 'package:vivensia/features/maintenance/data/repositories/in_memory_maintenance_repository.dart';
import 'package:vivensia/features/maintenance/presentation/screens/maintenance_detail_screen.dart';
import 'package:vivensia/features/maintenance/presentation/screens/maintenance_screen.dart';

import '../../helpers/pump_app.dart';

const _h = 'demo-household';

Future<InMemoryMaintenanceRepository> openMaintenance(
  WidgetTester tester,
  String route,
) async {
  final repo = InMemoryMaintenanceRepository.demo(clock: () => fixedMorning);
  await pumpVivensiaApp(
    tester,
    size: const Size(420, 1400),
    overrides: [maintenanceRepositoryProvider.overrideWithValue(repo)],
  );
  containerOf(tester).read(appRouterProvider).go(route);
  await settle(tester);
  return repo;
}

void main() {
  group('Mantenimiento', () {
    testWidgets('muestra revisiones ordenadas con aviso de atención y equipos', (
      tester,
    ) async {
      await openMaintenance(tester, AppRoutes.maintenance);
      expect(find.byType(MaintenanceScreen), findsOneWidget);
      expect(find.text('2 revisiones necesitan atención'), findsOneWidget);
      expect(find.text('Cambio de aceite'), findsOneWidget);
      expect(find.text('Limpiar filtros'), findsOneWidget);
      expect(find.text('Próximamente'), findsNothing);

      // Cambiar a la pestaña Equipos y ver estados de garantía.
      await tester.tap(find.text('Equipos'));
      await settle(tester);
      expect(find.text('Lavadora'), findsOneWidget);
      expect(find.text('Garantía por vencer'), findsOneWidget);
      expect(find.text('En garantía'), findsOneWidget);
    });

    testWidgets('crear un equipo y una revisión', (tester) async {
      final repo = await openMaintenance(tester, AppRoutes.maintenance);

      await tester.tap(find.text('Equipos'));
      await settle(tester);
      await tester.tap(find.text('Nuevo equipo'));
      await settle(tester);
      final assetFields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(assetFields.at(0), 'Caldera');
      await tester.enterText(assetFields.at(1), 'Marca Z');
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Guardar');
      expect(find.text('Caldera'), findsOneWidget);
      expect(
        (await repo.fetchAssets(_h)).map((a) => a.name),
        contains('Caldera'),
      );

      await tester.tap(find.text('Revisiones'));
      await settle(tester);
      await tester.tap(find.text('Nueva revisión'));
      await settle(tester);
      final taskFields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(taskFields.at(0), 'Purgar radiadores');
      await tester.enterText(taskFields.at(1), '12');
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Guardar');
      expect(find.text('Purgar radiadores'), findsOneWidget);
      final task = (await repo.fetchTasks(_h)).firstWhere(
        (t) => t.title == 'Purgar radiadores',
      );
      expect(task.intervalMonths, 12);
    });

    testWidgets('detalle: registrar revisión con coste, ver total y deshacer', (
      tester,
    ) async {
      final repo = await openMaintenance(
        tester,
        AppRoutes.maintenanceTask('demo-t-oil'),
      );
      expect(find.byType(MaintenanceDetailScreen), findsOneWidget);
      expect(find.text('Taller del barrio'), findsOneWidget);

      await tapInScreen<MaintenanceDetailScreen>(tester, 'Registrar revisión');
      final fields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), '45,50');
      await tester.enterText(fields.at(1), 'Filtro incluido');
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Guardar');

      expect(find.text('Revisión registrada'), findsOneWidget);
      expect(find.text('Filtro incluido'), findsOneWidget);
      var logs = await repo.fetchLogs(_h, 'demo-t-oil');
      expect(logs, hasLength(2));
      expect(logs.first.costCents, 4550);

      // Deshacer desde el SnackBar.
      await tester.tap(find.text('Deshacer'));
      await settle(tester);
      logs = await repo.fetchLogs(_h, 'demo-t-oil');
      expect(logs, hasLength(1));
    });
  });
}
