import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/features/gamification/application/gamification_providers.dart';
import 'package:vivensia/features/gamification/data/repositories/in_memory_gamification_repository.dart';
import 'package:vivensia/features/gamification/presentation/screens/gamification_screen.dart';
import 'package:vivensia/features/households/presentation/screens/family_screen.dart';

import '../../helpers/pump_app.dart';

const _h = 'demo-household';

Future<InMemoryGamificationRepository> openGamification(
  WidgetTester tester,
  String route,
) async {
  final repo = InMemoryGamificationRepository.demo(clock: () => fixedMorning);
  await pumpVivensiaApp(
    tester,
    size: const Size(420, 1500),
    overrides: [gamificationRepositoryProvider.overrideWithValue(repo)],
  );
  containerOf(tester).read(appRouterProvider).go(route);
  await settle(tester);
  return repo;
}

void main() {
  group('Gamificación / Mi familia', () {
    testWidgets('desde Mi familia abre Carga doméstica y logros', (
      tester,
    ) async {
      await openGamification(tester, AppRoutes.family);
      expect(find.byType(FamilyScreen), findsOneWidget);
      await tapInScreen<FamilyScreen>(tester, 'Carga doméstica y logros');
      expect(find.byType(GamificationScreen), findsOneWidget);
      expect(find.text('Brote'), findsOneWidget);
      expect(find.text('Racha de 3 días'), findsOneWidget);
      expect(find.text('Reparto de carga doméstica'), findsOneWidget);
      expect(find.text('Hogar equilibrado'), findsOneWidget);
    });

    testWidgets('registrar puntos, deshacer y personalizar la planta', (
      tester,
    ) async {
      final repo = await openGamification(tester, AppRoutes.familyProgress);
      await tester.tap(find.text('Registrar puntos'));
      await settle(tester);
      final fields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), '30');
      await tester.enterText(fields.at(1), 'Ordenar trastero');
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Guardar');

      expect(find.text('Puntos registrados'), findsOneWidget);
      expect(find.text('Ordenar trastero'), findsOneWidget);
      expect((await repo.fetchPoints(_h)), hasLength(6));

      await tester.tap(find.text('Deshacer'));
      await settle(tester);
      expect((await repo.fetchPoints(_h)), hasLength(5));

      // Personalizar nombre y meta de la planta del hogar.
      await tester.tap(find.byTooltip('Personalizar planta'));
      await settle(tester);
      final compFields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(compFields.at(0), 'Olivo');
      await tester.enterText(compFields.at(1), '150');
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Guardar');
      expect(find.text('Olivo'), findsOneWidget);
      final comp = await repo.fetchCompanion(_h);
      expect((comp.name, comp.weeklyGoal), ('Olivo', 150));
    });
  });
}
