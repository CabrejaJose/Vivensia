import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/navigation/more_screen.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/core/storage/key_value_store.dart';
import 'package:vivensia/core/utils/device_defaults.dart';
import 'package:vivensia/design_system/design_system.dart';
import 'package:vivensia/features/auth/domain/entities/auth_user.dart';
import 'package:vivensia/features/households/application/household_providers.dart';
import 'package:vivensia/features/households/data/repositories/in_memory_household_repository.dart';
import 'package:vivensia/features/households/domain/entities/household.dart';
import 'package:vivensia/features/households/presentation/screens/family_screen.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

const _ana = AuthUser(id: 'ana', email: 'ana@example.com');

Household _household(
  String id,
  String name, [
  HouseholdRole r = HouseholdRole.owner,
]) => Household(
  id: id,
  name: name,
  currencyCode: 'DOP',
  timeZone: 'America/Santo_Domingo',
  myRole: r,
);

HouseholdMember _member(String id, HouseholdRole role, [String? name]) =>
    HouseholdMember(
      userId: id,
      role: role,
      joinedAt: DateTime(2026),
      displayName: name,
    );

Future<void> tapButton(WidgetTester tester, String label) async {
  final target = find.widgetWithText(VivButton, label);
  await tester.ensureVisible(target.first);
  await tester.pump();
  await tester.tap(target.first);
  await settle(tester);
}

Future<void> pumpSignedIn(
  WidgetTester tester,
  InMemoryHouseholdRepository households, {
  KeyValueStore? store,
}) => pumpVivensiaApp(
  tester,
  authRepository: FakeAuthRepository(signedInAs: _ana),
  profileRepository: FakeProfileRepository(displayName: 'Ana'),
  overrides: [
    householdRepositoryProvider.overrideWithValue(households),
    keyValueStoreProvider.overrideWithValue(store ?? InMemoryKeyValueStore()),
    deviceDefaultsProvider.overrideWithValue(
      const DeviceDefaults(
        timeZone: 'America/Santo_Domingo',
        currencyCode: 'DOP',
      ),
    ),
  ],
);

Future<void> openFamily(WidgetTester tester) async {
  unawaitedPush(tester, AppRoutes.family);
  await settle(tester);
}

void unawaitedPush(WidgetTester tester, String route) {
  // El Future de push solo se completa al volver; no se espera.
  // ignore: discarded_futures
  containerOf(tester).read(appRouterProvider).push(route);
}

void main() {
  group('Sin hogar', () {
    testWidgets('lleva a crear o unirse y no deja entrar a la app', (
      tester,
    ) async {
      await pumpSignedIn(tester, InMemoryHouseholdRepository(userId: 'ana'));
      expect(find.text('Tu hogar'), findsOneWidget);
      containerOf(tester).read(appRouterProvider).go(AppRoutes.tasks);
      await settle(tester);
      expect(find.text('Tu hogar'), findsOneWidget);
    });

    testWidgets(
      'crear un hogar con los valores del dispositivo entra en Inicio',
      (tester) async {
        final repo = InMemoryHouseholdRepository(userId: 'ana');
        await pumpSignedIn(tester, repo);
        await tester.tap(find.text('Crear un hogar'));
        await settle(tester);
        await tapButton(tester, 'Crear hogar');
        expect(find.text('Escribe un nombre para el hogar'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField), '  Casa Pérez ');
        await tapButton(tester, 'Crear hogar');
        expect(find.text('Buenos días, Ana'), findsOneWidget);
        expect(find.text('Casa Pérez'), findsOneWidget);
        final [h] = await repo.fetchMyHouseholds();
        expect(h.currencyCode, 'DOP');
        expect(h.timeZone, 'America/Santo_Domingo');
      },
    );

    testWidgets('unirse con un código válido entra en ese hogar', (
      tester,
    ) async {
      final repo = InMemoryHouseholdRepository(userId: 'ana')
        ..addExternalHousehold(_household('h9', 'Casa de Luis'), 'LUZS2345');
      await pumpSignedIn(tester, repo);
      await tester.tap(find.text('Unirme con un código'));
      await settle(tester);
      await tester.enterText(find.byType(TextFormField), 'luzs-2345');
      await tapButton(tester, 'Unirme');
      expect(find.text('Casa de Luis'), findsOneWidget);
    });

    testWidgets('código con formato o valor inválido muestra el error', (
      tester,
    ) async {
      await pumpSignedIn(tester, InMemoryHouseholdRepository(userId: 'ana'));
      await tester.tap(find.text('Unirme con un código'));
      await settle(tester);
      await tester.enterText(find.byType(TextFormField), 'ABC');
      await tapButton(tester, 'Unirme');
      expect(find.text('El código tiene 8 letras y números'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'ZZZZ2222');
      await tapButton(tester, 'Unirme');
      expect(find.text('Ese código no es válido o ya se usó.'), findsOneWidget);
    });
  });

  group('Varios hogares', () {
    testWidgets('cambiar de hogar activo lo recuerda', (tester) async {
      final store = InMemoryKeyValueStore();
      final repo = InMemoryHouseholdRepository(
        userId: 'ana',
        households: [
          _household('a', 'Apartamento'),
          _household('b', 'Casa playa'),
        ],
        members: {
          'a': [_member('ana', HouseholdRole.owner)],
          'b': [_member('ana', HouseholdRole.member)],
        },
      );
      await pumpSignedIn(tester, repo, store: store);
      expect(find.text('Apartamento'), findsOneWidget);

      await tester.tap(find.text('Apartamento'));
      await settle(tester);
      expect(find.text('Tus hogares'), findsOneWidget);
      await tester.tap(find.text('Casa playa'));
      await settle(tester);
      expect(find.text('Casa playa'), findsOneWidget);
      expect(await store.getString('vivensia.activeHouseholdId'), 'b');
    });
  });

  group('Mi familia', () {
    InMemoryHouseholdRepository familyRepo({
      HouseholdRole myRole = HouseholdRole.owner,
    }) => InMemoryHouseholdRepository(
      userId: 'ana',
      households: [_household('h1', 'Casa Pérez', myRole)],
      members: {
        'h1': [
          _member('ana', myRole),
          _member('luis', HouseholdRole.admin, 'Luis'),
          _member('sofia', HouseholdRole.member, 'Sofía'),
        ],
      },
    );

    testWidgets('muestra integrantes con roles y a ti marcado', (tester) async {
      await pumpSignedIn(tester, familyRepo());
      await openFamily(tester);
      expect(find.text('Ana (tú)'), findsOneWidget);
      expect(find.text('Luis'), findsOneWidget);
      expect(find.text('Sofía'), findsOneWidget);
      expect(find.text('Titular'), findsWidgets);
    });

    testWidgets('invitar genera un código y queda como pendiente', (
      tester,
    ) async {
      await pumpSignedIn(tester, familyRepo());
      await openFamily(tester);
      await tapButton(tester, 'Invitar a alguien');
      expect(find.text('Invitar como'), findsOneWidget);
      await tester.tap(
        find.widgetWithText(VivButton, 'Invitar a alguien').last,
      );
      await settle(tester);
      expect(find.text('Comparte este código'), findsOneWidget);
      await tapButton(tester, 'Listo');
      expect(find.text('Invitaciones pendientes'), findsOneWidget);
    });

    testWidgets('el titular cambia el rol de un integrante', (tester) async {
      final repo = familyRepo();
      await pumpSignedIn(tester, repo);
      await openFamily(tester);
      await tester.tap(find.text('Sofía'));
      await settle(tester);
      await tester.tap(find.text('Hacer admin'));
      await settle(tester);
      final members = await repo.fetchMembers('h1');
      expect(
        members.firstWhere((m) => m.userId == 'sofia').role,
        HouseholdRole.admin,
      );
    });

    testWidgets('quitar a alguien pide confirmación', (tester) async {
      final repo = familyRepo();
      await pumpSignedIn(tester, repo);
      await openFamily(tester);
      await tester.tap(find.text('Sofía'));
      await settle(tester);
      await tester.tap(find.text('Quitar del hogar'));
      await settle(tester);
      expect(find.text('¿Quitar a Sofía?'), findsOneWidget);
      await tester.tap(find.widgetWithText(VivButton, 'Quitar'));
      await settle(tester);
      expect(
        (await repo.fetchMembers('h1')).map((m) => m.userId),
        isNot(contains('sofia')),
      );
    });

    testWidgets('el último titular no puede salir y lo explica', (
      tester,
    ) async {
      await pumpSignedIn(tester, familyRepo());
      await openFamily(tester);
      await tapButton(tester, 'Salir del hogar');
      await tester.tap(find.widgetWithText(VivButton, 'Salir'));
      await settle(tester);
      expect(
        find.textContaining('Eres la única persona titular'),
        findsOneWidget,
      );
    });

    testWidgets('eliminar el único hogar vuelve a "Tu hogar"', (tester) async {
      await pumpSignedIn(tester, familyRepo());
      await openFamily(tester);
      await tapButton(tester, 'Eliminar hogar');
      await tester.tap(find.widgetWithText(VivButton, 'Eliminar'));
      await settle(tester);
      expect(find.text('Tu hogar'), findsOneWidget);
    });

    testWidgets('un integrante no puede invitar ni gestionar a otros', (
      tester,
    ) async {
      await pumpSignedIn(tester, familyRepo(myRole: HouseholdRole.member));
      await openFamily(tester);
      expect(find.widgetWithText(VivButton, 'Invitar a alguien'), findsNothing);
      expect(find.byTooltip('Editar hogar'), findsNothing);
      expect(find.widgetWithText(VivButton, 'Eliminar hogar'), findsNothing);
      await tester.tap(find.text('Luis'));
      await settle(tester);
      expect(find.text('Quitar del hogar'), findsNothing);
    });

    testWidgets('Mi familia se abre desde Más (ya no es "Próximamente")', (
      tester,
    ) async {
      await pumpSignedIn(tester, familyRepo());
      containerOf(tester).read(appRouterProvider).go(AppRoutes.more);
      await settle(tester);
      await tapInScreen<MoreScreen>(tester, 'Mi familia');
      expect(find.byType(FamilyScreen), findsOneWidget);
      expect(find.text('Próximamente'), findsNothing);
    });
  });

  test('el repositorio por defecto es el hogar de demostración', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final repo = container.read(householdRepositoryProvider);
    final [h] = await repo.fetchMyHouseholds();
    expect(h.isDemo, isTrue);
    expect(await repo.fetchMembers(h.id), hasLength(3));
  });
}
