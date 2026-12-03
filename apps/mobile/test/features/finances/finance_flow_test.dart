import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/features/finances/application/finance_providers.dart';
import 'package:vivensia/features/finances/data/repositories/in_memory_finance_repository.dart';
import 'package:vivensia/features/finances/domain/entities/finance.dart';
import 'package:vivensia/features/finances/presentation/screens/finance_detail_screens.dart';
import 'package:vivensia/features/finances/presentation/screens/finances_screen.dart';

import '../../helpers/pump_app.dart';

const _h = 'demo-household';

Future<InMemoryFinanceRepository> openFinances(
  WidgetTester tester, {
  String route = AppRoutes.finances,
}) async {
  final repo = InMemoryFinanceRepository.demo(clock: () => fixedMorning);
  await pumpVivensiaApp(
    tester,
    size: const Size(420, 1800),
    overrides: [financeRepositoryProvider.overrideWithValue(repo)],
  );
  containerOf(tester).read(appRouterProvider).go(route);
  await settle(tester);
  return repo;
}

void main() {
  testWidgets('resumen del mes: ingresos, gastos, presupuestos y aviso', (
    tester,
  ) async {
    await openFinances(tester);
    expect(find.text('Noviembre de 2026'), findsOneWidget);
    expect(find.textContaining('45.000,00'), findsWidgets, reason: 'ingresos');
    expect(find.textContaining('11.000,00'), findsOneWidget, reason: 'gastos');
    expect(find.textContaining('34.000,00'), findsOneWidget, reason: 'balance');
    expect(find.textContaining('Te pasaste 200,00'), findsOneWidget);
    expect(find.text('Presupuestos'), findsOneWidget);
    expect(find.text('Cuenta de Luis'), findsNothing);
    expect(find.text('Próximamente'), findsNothing);
  });

  testWidgets('cambiar de mes muestra el mes anterior vacío', (tester) async {
    await openFinances(tester);
    await tester.tap(find.byTooltip('Mes anterior'));
    await settle(tester);
    expect(find.text('Octubre de 2026'), findsOneWidget);
    expect(find.text('Aún no hay gastos este mes.'), findsOneWidget);
  });

  testWidgets('registrar un gasto dividido en la cuenta compartida', (
    tester,
  ) async {
    final repo = await openFinances(tester);
    await tester.tap(find.text('Nuevo movimiento'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, '90');
    await tapInScreen<BottomSheet>(tester, 'Supermercado');
    await tapInScreen<BottomSheet>(tester, 'Dividir a partes iguales');
    await tapInScreen<BottomSheet>(tester, 'Guardar');
    final txs = await repo.fetchTransactions(_h);
    final added = txs.firstWhere((t) => t.cents == 9000);
    expect(added.accountId, 'demo-shared');
    expect(added.kind, TransactionKind.expense);
    expect(added.splits.map((s) => s.cents), [3000, 3000, 3000]);
    expect(find.textContaining('11.090,00'), findsOneWidget);
  });

  testWidgets('el importe es obligatorio', (tester) async {
    await openFinances(tester);
    await tester.tap(find.text('Nuevo movimiento'));
    await settle(tester);
    await tapInScreen<BottomSheet>(tester, 'Guardar');
    expect(find.text('Escribe un importe mayor que 0'), findsOneWidget);
  });

  testWidgets('saldos: sugiere pagos y liquidar deja a todos a mano', (
    tester,
  ) async {
    final repo = await openFinances(tester, route: AppRoutes.financeBalances);
    expect(find.byType(BalancesScreen), findsOneWidget);
    expect(find.text('Pagos sugeridos'), findsOneWidget);
    // Sofía debe 2.066,66 a «tú» y 366,67 a Luis.
    expect(find.textContaining('Te debe 2.066,66'), findsOneWidget);
    while (find.text('Registrar pago').evaluate().isNotEmpty) {
      final button = find.text('Registrar pago').first;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await settle(tester);
    }
    expect(find.textContaining('Están a mano'), findsOneWidget);
    final settlements = (await repo.fetchTransactions(_h))
        .where((t) => t.kind == TransactionKind.settlement);
    expect(settlements, hasLength(2));
  });

  testWidgets('crear una cuenta personal', (tester) async {
    final repo = await openFinances(tester, route: AppRoutes.financeAccounts);
    await tester.tap(find.text('Nueva cuenta'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Tarjeta');
    await tapInScreen<BottomSheet>(tester, 'Personal');
    expect(
      find.text('Solo tú verás esta cuenta y sus movimientos.'),
      findsOneWidget,
    );
    await tapInScreen<BottomSheet>(tester, 'Guardar');
    final created = (await repo.fetchAccounts(_h))
        .firstWhere((a) => a.name == 'Tarjeta');
    expect(created.isPersonal, isTrue);
    expect(find.text('Tarjeta'), findsWidgets);
  });

  testWidgets('registrar el pago de un recurrente avanza el vencimiento', (
    tester,
  ) async {
    final repo = await openFinances(tester, route: AppRoutes.financeRecurring);
    expect(find.byType(RecurringScreen), findsOneWidget);
    expect(find.textContaining('Total mensual'), findsOneWidget);
    final before = (await repo.fetchRecurring(_h))
        .firstWhere((r) => r.name == 'Streaming');
    final tile = find
        .ancestor(of: find.text('Streaming'), matching: find.byType(Column))
        .first;
    await tester.tap(
      find.descendant(of: tile, matching: find.text('Registrar pago')),
    );
    await settle(tester);
    final after = (await repo.fetchRecurring(_h))
        .firstWhere((r) => r.name == 'Streaming');
    expect(after.nextDueOn.month, before.nextDueOn.month + 1);
    expect(find.text('Pago registrado'), findsOneWidget);
  });

  testWidgets('presupuesto nuevo desde la lista de categorías', (tester) async {
    await openFinances(tester, route: AppRoutes.financeBudgets);
    await tapInScreen<BudgetsScreen>(tester, 'Transporte');
    await tester.enterText(find.byType(TextFormField).first, '3000');
    await tapInScreen<BottomSheet>(tester, 'Guardar');
    expect(find.textContaining('de 3.000,00'), findsOneWidget);
  });

  testWidgets('FinancesScreen enlaza a las subpantallas', (tester) async {
    await openFinances(tester);
    expect(find.byType(FinancesScreen), findsOneWidget);
    await tapInScreen<FinancesScreen>(tester, 'Cuentas');
    expect(find.byType(AccountsScreen), findsOneWidget);
    expect(find.text('Cuenta de la casa'), findsOneWidget);
  });
}
