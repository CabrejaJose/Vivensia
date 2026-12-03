import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/features/kitchen/application/kitchen_providers.dart';
import 'package:vivensia/features/kitchen/data/repositories/in_memory_kitchen_repository.dart';
import 'package:vivensia/features/kitchen/domain/entities/kitchen.dart';
import 'package:vivensia/features/kitchen/presentation/screens/meal_plan_screen.dart';
import 'package:vivensia/features/kitchen/presentation/screens/pantry_screen.dart';
import 'package:vivensia/features/kitchen/presentation/screens/recipe_detail_screen.dart';
import 'package:vivensia/features/kitchen/presentation/screens/recipes_screen.dart';
import 'package:vivensia/features/shopping/application/shopping_providers.dart';
import 'package:vivensia/features/shopping/data/repositories/in_memory_shopping_repository.dart';

import '../../helpers/pump_app.dart';

const _h = 'demo-household';

class Repos {
  Repos(this.kitchen, this.shopping);
  final InMemoryKitchenRepository kitchen;
  final InMemoryShoppingRepository shopping;
}

Future<Repos> openKitchen(WidgetTester tester, String route) async {
  final kitchen = InMemoryKitchenRepository.demo(clock: () => fixedMorning);
  final shopping = InMemoryShoppingRepository.demo(clock: () => fixedMorning);
  await pumpVivensiaApp(
    tester,
    size: const Size(420, 1800),
    overrides: [
      kitchenRepositoryProvider.overrideWithValue(kitchen),
      shoppingRepositoryProvider.overrideWithValue(shopping),
    ],
  );
  containerOf(tester).read(appRouterProvider).go(route);
  await settle(tester);
  return Repos(kitchen, shopping);
}

Future<List<String>> shoppingNames(InMemoryShoppingRepository r) async =>
    (await r.watchItems('demo-list').first).map((i) => i.name).toList();

void main() {
  group('Recetas', () {
    testWidgets('lista con lo que falta y búsqueda', (tester) async {
      await openKitchen(tester, AppRoutes.recipes);
      expect(find.byType(RecipesScreen), findsOneWidget);
      expect(find.text('Tortilla de patatas'), findsOneWidget);
      expect(find.text('Falta 1 ingrediente'), findsOneWidget);
      expect(find.text('Faltan 3 ingredientes'), findsNWidgets(2));
      await tester.enterText(find.byType(TextField).first, 'arroz');
      await settle(tester);
      expect(find.text('Arroz con pollo'), findsOneWidget);
      expect(find.text('Tortilla de patatas'), findsNothing);
      expect(find.text('Próximamente'), findsNothing);
    });

    testWidgets('detalle: raciones ajustables y lo que falta va a la compra', (
      tester,
    ) async {
      final repos = await openKitchen(
        tester,
        AppRoutes.recipe('demo-r-tortilla'),
      );
      expect(find.byType(RecipeDetailScreen), findsOneWidget);
      expect(find.text('6 Huevos'), findsOneWidget);
      expect(find.text('4 raciones'), findsOneWidget);
      await tester.tap(find.byTooltip('Menos raciones'));
      await tester.pump();
      await tester.tap(find.byTooltip('Menos raciones'));
      await settle(tester);
      expect(find.text('2 raciones'), findsOneWidget);
      expect(find.text('3 Huevos'), findsOneWidget);
      expect(find.text('250 g Patatas'), findsOneWidget);

      await tapInScreen<RecipeDetailScreen>(
        tester,
        'Añadir lo que falta a la compra',
      );
      expect(find.text('Añadido a «Supermercado»'), findsOneWidget);
      expect(await shoppingNames(repos.shopping), contains('Cebolla'));
      expect(
        await shoppingNames(repos.shopping),
        isNot(contains('Patatas')),
        reason: 'solo lo que falta',
      );
    });

    testWidgets('crear una receta interpreta los ingredientes', (tester) async {
      final repos = await openKitchen(tester, AppRoutes.recipes);
      await tester.tap(find.text('Nueva receta'));
      await settle(tester);
      final fields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), 'Crepes');
      await tester.enterText(fields.at(4), '250 g harina\n3 huevos\nsal');
      await tester.enterText(fields.at(5), 'Mezclar.\nCocinar en sartén.');
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Guardar');
      expect(find.byType(RecipeDetailScreen), findsOneWidget);
      final crepes = (await repos.kitchen.fetchRecipes(_h))
          .firstWhere((r) => r.title == 'Crepes');
      expect(crepes.ingredients.map((i) => (i.quantity, i.unit, i.name)), [
        (250.0, 'g', 'harina'),
        (3.0, null, 'huevos'),
        (null, null, 'sal'),
      ]);
      expect(crepes.steps, hasLength(2));
      expect(
        find.text('Falta 1 ingrediente'),
        findsOneWidget,
        reason: 'harina',
      );
    });

    testWidgets('eliminar una receta la quita del recetario y del menú', (
      tester,
    ) async {
      final repos = await openKitchen(
        tester,
        AppRoutes.recipe('demo-r-tortilla'),
      );
      await tester.tap(find.byTooltip('Eliminar receta'));
      await settle(tester);
      await tester.tap(find.text('Eliminar').last);
      await settle(tester);
      expect(
        (await repos.kitchen.fetchRecipes(_h)).map((r) => r.id),
        isNot(contains('demo-r-tortilla')),
      );
      final plan = await repos.kitchen.fetchPlan(
        _h,
        DateTime(2026, 11, 23),
        DateTime(2026, 11, 30),
      );
      expect(plan.map((e) => e.recipeId), isNot(contains('demo-r-tortilla')));
    });
  });

  group('Menú semanal', () {
    testWidgets('muestra la semana y añade lo que falta', (tester) async {
      final repos = await openKitchen(tester, AppRoutes.mealPlan);
      expect(find.byType(MealPlanScreen), findsOneWidget);
      expect(find.text('Sobras'), findsOneWidget);
      expect(find.text('Tortilla de patatas'), findsOneWidget);
      await tapInScreen<MealPlanScreen>(
        tester,
        'Añadir lo que falta de la semana (7)',
      );
      final names = await shoppingNames(repos.shopping);
      expect(names, containsAll(['Cebolla', 'Pollo', 'Aguacates']));
    });

    testWidgets('planificar un hueco con texto libre y quitarlo', (
      tester,
    ) async {
      final repos = await openKitchen(tester, AppRoutes.mealPlan);
      final slots = find.descendant(
        of: find.byType(MealPlanScreen),
        matching: find.text('Sin planificar'),
      );
      await tester.tap(slots.first);
      await settle(tester);
      await tester.enterText(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        ),
        'Pizza',
      );
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Guardar');
      expect(find.text('Pizza'), findsOneWidget);
      var plan = await repos.kitchen.fetchPlan(
        _h,
        DateTime(2026, 11, 23),
        DateTime(2026, 11, 30),
      );
      final pizza = plan.firstWhere((e) => e.title == 'Pizza');
      expect(
        (pizza.date, pizza.meal),
        (DateTime(2026, 11, 23), Meal.breakfast),
      );

      await tester.tap(find.text('Pizza'));
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Quitar del menú');
      expect(find.text('Pizza'), findsNothing);
      plan = await repos.kitchen.fetchPlan(
        _h,
        DateTime(2026, 11, 23),
        DateTime(2026, 11, 30),
      );
      expect(plan.where((e) => e.title == 'Pizza'), isEmpty);
    });

    testWidgets('elegir una receta para un hueco', (tester) async {
      final repos = await openKitchen(tester, AppRoutes.mealPlan);
      await tester.tap(
        find
            .descendant(
              of: find.byType(MealPlanScreen),
              matching: find.text('Sin planificar'),
            )
            .first,
      );
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Arroz con pollo');
      final plan = await repos.kitchen.fetchPlan(
        _h,
        DateTime(2026, 11, 23),
        DateTime(2026, 11, 24),
      );
      expect(plan.single.recipeId, 'demo-r-arroz');
    });
  });

  group('Despensa', () {
    testWidgets('agrupa por ubicación y avisa de caducidad y existencias', (
      tester,
    ) async {
      await openKitchen(tester, AppRoutes.pantry);
      expect(find.byType(PantryScreen), findsOneWidget);
      expect(find.text('3 productos necesitan atención'), findsOneWidget);
      expect(find.text('Caducado'), findsOneWidget, reason: 'yogur');
      expect(find.text('Caduca en 2 días'), findsOneWidget, reason: 'leche');
      expect(find.text('Quedan pocos'), findsOneWidget, reason: 'arroz');
      expect(find.text('Nevera'), findsOneWidget);
      expect(find.text('Congelador'), findsOneWidget);
    });

    testWidgets('sumar y restar existencias', (tester) async {
      final repos = await openKitchen(tester, AppRoutes.pantry);
      final row = find
          .ancestor(of: find.text('Arroz'), matching: find.byType(InkWell))
          .first;
      await tester.tap(
        find.descendant(of: row, matching: find.byTooltip('Sumar uno')),
      );
      await settle(tester);
      var arroz = (await repos.kitchen.fetchPantry(_h))
          .firstWhere((p) => p.name == 'Arroz');
      expect(arroz.quantity, 2);
      expect(find.text('Quedan pocos'), findsNothing);
      await tester.tap(
        find.descendant(of: row, matching: find.byTooltip('Restar uno')),
      );
      await settle(tester);
      await tester.tap(
        find.descendant(of: row, matching: find.byTooltip('Restar uno')),
      );
      await settle(tester);
      arroz = (await repos.kitchen.fetchPantry(_h))
          .firstWhere((p) => p.name == 'Arroz');
      expect(arroz.quantity, 0, reason: 'nunca baja de 0');
    });

    testWidgets('reponer lo que queda poco y añadir un producto', (
      tester,
    ) async {
      final repos = await openKitchen(tester, AppRoutes.pantry);
      await tapInScreen<PantryScreen>(
        tester,
        'Añadir lo que queda poco a la compra',
      );
      expect(await shoppingNames(repos.shopping), contains('Arroz'));

      await tester.tap(find.text('Añadir a la despensa'));
      await settle(tester);
      final fields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), 'Queso');
      await tester.enterText(fields.at(1), '0,5');
      await tester.enterText(fields.at(2), 'kg');
      await settle(tester);
      await tapInScreen<BottomSheet>(tester, 'Nevera');
      await tapInScreen<BottomSheet>(tester, 'Guardar');
      final queso = (await repos.kitchen.fetchPantry(_h))
          .firstWhere((p) => p.name == 'Queso');
      expect(
        (queso.quantity, queso.unit, queso.location),
        (0.5, 'kg', PantryLocation.fridge),
      );
      expect(find.text('0,5 kg'), findsOneWidget);
    });
  });
}
