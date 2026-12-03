import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/design_system/design_system.dart';
import 'package:vivensia/features/shopping/application/shopping_providers.dart';
import 'package:vivensia/features/shopping/data/repositories/in_memory_shopping_repository.dart';
import 'package:vivensia/features/shopping/domain/entities/shopping.dart';

import '../../helpers/pump_app.dart';

Future<InMemoryShoppingRepository> openShopping(
  WidgetTester tester, {
  InMemoryShoppingRepository? repo,
}) async {
  final r = repo ?? InMemoryShoppingRepository.demo(clock: () => fixedMorning);
  await pumpVivensiaApp(
    tester,
    size: const Size(420, 1600),
    overrides: [shoppingRepositoryProvider.overrideWithValue(r)],
  );
  containerOf(tester).read(appRouterProvider).go(AppRoutes.shopping);
  await settle(tester);
  return r;
}

Future<List<ShoppingItem>> itemsOf(InMemoryShoppingRepository r) =>
    r.watchItems('demo-list').first;

void main() {
  testWidgets('muestra la lista agrupada por pasillos con coste estimado', (
    tester,
  ) async {
    await openShopping(tester);
    expect(find.text('Supermercado'), findsOneWidget);
    expect(find.text('8 productos pendientes'), findsOneWidget);
    expect(find.textContaining('Estimado:'), findsOneWidget);
    expect(find.text('Lácteos y huevos'), findsOneWidget);
    expect(find.text('Limpieza'), findsOneWidget);
    expect(find.text('Próximamente'), findsNothing);
  });

  testWidgets('añadir un producto lo clasifica; repetirlo suma cantidad', (
    tester,
  ) async {
    final repo = await openShopping(tester);
    await tester.enterText(find.byType(TextField).last, 'Manzanas');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    var manzanas = (await itemsOf(repo))
        .firstWhere((i) => i.name == 'Manzanas');
    expect(manzanas.category, 'produce');
    expect(find.text('Frutas y verduras'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'manzanas');
    await tester.tap(find.byTooltip('Añadir producto'));
    await settle(tester);
    final all = (await itemsOf(repo))
        .where((i) => i.name.toLowerCase() == 'manzanas');
    expect(all, hasLength(1), reason: 'sin duplicados');
    manzanas = all.single;
    expect(manzanas.quantity, 2);
  });

  testWidgets('frecuentes se añaden con un toque', (tester) async {
    final repo = await openShopping(tester);
    final chip = find.widgetWithText(ActionChip, 'Café');
    await tester.scrollUntilVisible(
      chip,
      120,
      scrollable: find
          .ancestor(
            of: find.byType(ActionChip).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await settle(tester);
    expect((await itemsOf(repo)).map((i) => i.name), contains('Café'));
  });

  testWidgets('marcar mueve al carrito y "Quitar comprados" los elimina', (
    tester,
  ) async {
    final repo = await openShopping(tester);
    final pan = find.ancestor(
      of: find.text('Pan'),
      matching: find.byType(ListTile),
    );
    await tester.tap(find.descendant(of: pan, matching: find.byType(Checkbox)));
    await settle(tester);
    expect(find.text('En el carrito (1)'), findsOneWidget);
    expect(find.text('7 productos pendientes'), findsOneWidget);

    await tester.ensureVisible(find.text('Quitar comprados'));
    await tester.tap(find.text('Quitar comprados'));
    await settle(tester);
    expect((await itemsOf(repo)).map((i) => i.name), isNot(contains('Pan')));
  });

  testWidgets('editar el precio actualiza la estimación', (tester) async {
    final repo = await openShopping(tester);
    await tester.tap(find.text('Detergente'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio estimado (DOP)'),
      '400',
    );
    await tester.ensureVisible(find.widgetWithText(VivButton, 'Guardar'));
    await tester.tap(find.widgetWithText(VivButton, 'Guardar'));
    await settle(tester);
    final det = (await itemsOf(repo)).firstWhere((i) => i.name == 'Detergente');
    expect(det.priceCents, 40000);
  });

  testWidgets('un cambio hecho desde otro teléfono aparece al instante', (
    tester,
  ) async {
    final repo = await openShopping(tester);
    repo.simulateRemoteAdd(
      ShoppingItem(
        id: 'remoto',
        householdId: 'demo-household',
        listId: 'demo-list',
        name: 'Yogur',
        category: 'dairy',
        createdAt: fixedMorning,
      ),
    );
    await settle(tester);
    expect(find.text('Yogur'), findsOneWidget);
    expect(find.text('9 productos pendientes'), findsOneWidget);
  });

  testWidgets('crear una lista nueva desde vacío', (tester) async {
    final repo = await openShopping(tester, repo: InMemoryShoppingRepository());
    expect(find.text('Crea tu primera lista'), findsOneWidget);
    await tester.tap(find.widgetWithText(VivButton, 'Nueva lista'));
    await settle(tester);
    await tester.tap(find.widgetWithText(VivButton, 'Guardar'));
    await settle(tester);
    expect(
      (await repo.fetchLists('demo-household')).single.name,
      'Supermercado',
    );
    expect(find.text('Tu lista está vacía'), findsOneWidget);
  });

  testWidgets('tarjetas de fidelidad: ver y añadir', (tester) async {
    final repo = await openShopping(tester);
    await tester.tap(find.byTooltip('Tarjetas de fidelidad'));
    await settle(tester);
    expect(find.text('6012 3456 7890'), findsOneWidget);
    await tester.tap(find.text('Añadir tarjeta'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tienda'),
      'Farmacia',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Número de tarjeta'),
      '999',
    );
    await tester.tap(find.widgetWithText(VivButton, 'Guardar'));
    await settle(tester);
    expect(
      (await repo.fetchLoyaltyCards('demo-household')).map((c) => c.store),
      contains('Farmacia'),
    );
  });
}
