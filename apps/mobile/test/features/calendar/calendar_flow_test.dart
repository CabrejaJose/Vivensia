import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/features/calendar/application/calendar_providers.dart';
import 'package:vivensia/features/calendar/data/repositories/in_memory_calendar_repository.dart';
import 'package:vivensia/features/calendar/domain/entities/calendar_event.dart';
import 'package:vivensia/features/calendar/presentation/screens/calendar_screen.dart';

import '../../helpers/pump_app.dart';

const _h = 'demo-household';

Future<InMemoryCalendarRepository> openAgenda(WidgetTester tester) async {
  final repo = InMemoryCalendarRepository.demo(clock: () => fixedMorning);
  await pumpVivensiaApp(
    tester,
    size: const Size(420, 1600),
    overrides: [calendarRepositoryProvider.overrideWithValue(repo)],
  );
  containerOf(tester).read(appRouterProvider).go(AppRoutes.agenda);
  await settle(tester);
  return repo;
}

Finder dayCell(String label) => find.bySemanticsLabel(RegExp('^$label,'));

Future<void> tapDay(WidgetTester tester, String label) async {
  await tester.tap(dayCell(label));
  await settle(tester);
}

void main() {
  testWidgets('muestra el mes y los eventos de hoy en la zona del hogar', (
    tester,
  ) async {
    await openAgenda(tester);
    expect(find.byType(CalendarScreen), findsOneWidget);
    expect(find.text('Noviembre de 2026'), findsOneWidget);
    expect(find.text('Martes, 24 de noviembre'), findsOneWidget);
    expect(find.text('Recoger paquete'), findsOneWidget);
    expect(find.text('12:00 – 12:30'), findsOneWidget);
    expect(find.textContaining('America/Santo_Domingo'), findsOneWidget);
    expect(find.text('Próximamente'), findsNothing);
  });

  testWidgets('elegir un día muestra sus eventos (incluidas repeticiones)', (
    tester,
  ) async {
    await openAgenda(tester);
    await tapDay(tester, 'Miércoles, 25 de noviembre');
    expect(find.text('Pediatra de Sofía'), findsOneWidget);
    expect(
      find.text('Clase de natación'),
      findsOneWidget,
      reason: 'serie semanal',
    );
    expect(find.text('Cada semana'), findsOneWidget);
    expect(find.textContaining('Centro médico'), findsOneWidget);
  });

  testWidgets('día sin eventos y navegación por meses', (tester) async {
    await openAgenda(tester);
    await tapDay(tester, 'Lunes, 23 de noviembre');
    expect(find.text('No hay eventos este día.'), findsOneWidget);
    await tester.tap(find.byTooltip('Mes siguiente'));
    await settle(tester);
    expect(find.text('Diciembre de 2026'), findsOneWidget);
    await tester.tap(find.byTooltip('Hoy'));
    await settle(tester);
    expect(find.text('Noviembre de 2026'), findsOneWidget);
    expect(find.text('Recoger paquete'), findsOneWidget);
  });

  testWidgets('vista de semana', (tester) async {
    await openAgenda(tester);
    await tester.tap(find.text('Semana'));
    await settle(tester);
    expect(find.text('23 nov – 29 nov'), findsOneWidget);
    await tester.tap(find.byTooltip('Semana siguiente'));
    await settle(tester);
    expect(find.text('30 nov – 6 dic'), findsOneWidget);
    expect(find.text('Martes, 1 de diciembre'), findsOneWidget);
  });

  testWidgets('crear un evento lo guarda en UTC y aparece en el día', (
    tester,
  ) async {
    final repo = await openAgenda(tester);
    await tester.tap(find.text('Nuevo evento'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Dentista');
    await settle(tester);
    await tapInScreen<BottomSheet>(tester, 'Salud');
    await tapInScreen<BottomSheet>(tester, 'Guardar');
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Dentista'), findsOneWidget);
    final created = (await repo.fetchEvents(_h))
        .firstWhere((e) => e.title == 'Dentista');
    expect(created.category, EventCategory.health);
    expect(created.startsAt.isUtc, isTrue);
    expect(
      created.endsAt.difference(created.startsAt),
      const Duration(hours: 1),
    );
  });

  testWidgets('el título es obligatorio', (tester) async {
    await openAgenda(tester);
    await tester.tap(find.text('Nuevo evento'));
    await settle(tester);
    await tapInScreen<BottomSheet>(tester, 'Guardar');
    expect(find.text('Escribe un título'), findsOneWidget);
  });

  testWidgets('editar y eliminar un evento', (tester) async {
    final repo = await openAgenda(tester);
    await tester.tap(find.text('Recoger paquete'));
    await settle(tester);
    expect(find.text('Editar evento'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).first,
      'Recoger paquete de Luis',
    );
    await settle(tester);
    await tapInScreen<BottomSheet>(tester, 'Guardar');
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Recoger paquete de Luis'), findsOneWidget);
    expect(
      (await repo.fetchEvents(_h)).firstWhere((e) => e.id == 'demo-ev-1').title,
      'Recoger paquete de Luis',
    );

    await tester.tap(find.text('Recoger paquete de Luis'));
    await settle(tester);
    await tapInScreen<BottomSheet>(tester, 'Eliminar evento');
    await tester.tap(find.text('Eliminar').last);
    await settle(tester);
    expect(find.text('Recoger paquete de Luis'), findsNothing);
    expect(
      (await repo.fetchEvents(_h)).where((e) => e.id == 'demo-ev-1'),
      isEmpty,
    );
  });

  testWidgets('el día indica cuántos eventos tiene (accesibilidad)', (
    tester,
  ) async {
    await openAgenda(tester);
    expect(
      find.bySemanticsLabel('Miércoles, 25 de noviembre, 2 eventos'),
      findsOneWidget,
    );
  });
}
