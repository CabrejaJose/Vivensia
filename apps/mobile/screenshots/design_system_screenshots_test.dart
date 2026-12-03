// Genera capturas reales renderizadas por el motor de Flutter (no emulador).
// No forma parte de `flutter test` por defecto (está fuera de test/).
//
//   flutter test screenshots --update-goldens
//
// Las imágenes se escriben en screenshots/goldens/.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/app.dart';
import 'package:vivensia/app/config/app_config.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/core/utils/clock.dart';
import 'package:vivensia/design_system/design_system.dart';
import 'package:vivensia/features/auth/application/auth_providers.dart';

import 'package:vivensia/features/auth/domain/entities/auth_user.dart';
import 'package:vivensia/features/profile/application/profile_providers.dart';

import '../test/helpers/fake_auth_repository.dart';
import '../test/helpers/fake_profile_repository.dart';

Future<void> loadFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final loader = FontLoader(family);
    for (final a in assets) {
      loader.addFont(rootBundle.load(a));
    }
    await loader.load();
  }

  await load('Manrope', [
    'assets/fonts/manrope/Manrope-SemiBold.ttf',
    'assets/fonts/manrope/Manrope-Bold.ttf',
    'assets/fonts/manrope/Manrope-ExtraBold.ttf',
  ]);
  await load('Inter', [
    'assets/fonts/inter/Inter-Regular.ttf',
    'assets/fonts/inter/Inter-Medium.ttf',
    'assets/fonts/inter/Inter-SemiBold.ttf',
  ]);
  await load('packages/lucide_icons_flutter/Lucide', [
    'packages/lucide_icons_flutter/assets/lucide.ttf',
  ]);
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  required Size size,
  required Locale locale,
  bool signedOut = false,
  String? profileName,
  bool signedIn = false,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        const AppConfig(environment: AppEnvironment.development),
      ),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 24, 9)),
      if (signedOut)
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      if (signedIn) ...[
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            signedInAs: const AuthUser(id: 'user-1', email: 'ana@example.com'),
          ),
        ),
        profileRepositoryProvider.overrideWithValue(
          FakeProfileRepository(displayName: profileName),
        ),
      ],
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const VivensiaApp()),
  );
  await settle(tester);
  return container;
}

Future<void> shot(
  WidgetTester tester, {
  required String name,
  required String route,
  ThemeMode mode = ThemeMode.light,
  Size size = const Size(390, 844),
  Locale locale = const Locale('es'),
  bool signedOut = false,
}) async {
  final c = await pumpApp(
    tester,
    size: size,
    locale: locale,
    signedOut: signedOut,
  );
  c.read(themeModeProvider.notifier).set(mode);
  c.read(appRouterProvider).go(route);
  await settle(tester);
  await expectLater(
    find.byType(VivensiaApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(loadFonts);

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    final m = mode.name;
    testWidgets(
      'inicio $m',
      (t) => shot(t, name: 'home_$m', route: AppRoutes.home, mode: mode),
    );
    testWidgets(
      'inicio completo $m',
      (t) => shot(
        t,
        name: 'home_full_$m',
        route: AppRoutes.home,
        mode: mode,
        size: const Size(390, 1400),
      ),
    );
    testWidgets(
      'más $m',
      (t) => shot(
        t,
        name: 'more_$m',
        route: AppRoutes.more,
        mode: mode,
        size: const Size(390, 1250),
      ),
    );
    testWidgets(
      'sistema de diseño $m',
      (t) => shot(
        t,
        name: 'design_system_$m',
        route: AppRoutes.designSystem,
        mode: mode,
        size: const Size(390, 4300),
      ),
    );
  }
  testWidgets(
    'tareas',
    (t) => shot(t, name: 'tasks_light', route: AppRoutes.tasks),
  );
  testWidgets(
    'próximamente',
    (t) => shot(
      t,
      name: 'coming_soon_maintenance_light',
      route: AppRoutes.module('maintenance'),
    ),
  );
  testWidgets(
    'inicio inglés',
    (t) => shot(
      t,
      name: 'home_en_light',
      route: AppRoutes.home,
      locale: const Locale('en'),
    ),
  );
  testWidgets(
    'inicio tablet',
    (t) => shot(
      t,
      name: 'home_tablet_light',
      route: AppRoutes.home,
      size: const Size(820, 1180),
    ),
  );
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    final m = mode.name;
    testWidgets(
      'bienvenida $m',
      (t) => shot(
        t,
        name: 'auth_welcome_$m',
        route: AppRoutes.welcome,
        mode: mode,
        signedOut: true,
      ),
    );
    testWidgets(
      'iniciar sesión $m',
      (t) => shot(
        t,
        name: 'auth_sign_in_$m',
        route: AppRoutes.signIn,
        mode: mode,
        signedOut: true,
      ),
    );
    testWidgets(
      'registro $m',
      (t) => shot(
        t,
        name: 'auth_sign_up_$m',
        route: AppRoutes.signUp,
        mode: mode,
        signedOut: true,
      ),
    );
  }
  testWidgets('iniciar sesión con errores', (t) async {
    final c = await pumpApp(
      t,
      size: const Size(390, 844),
      locale: const Locale('es'),
      signedOut: true,
    );
    c.read(appRouterProvider).go(AppRoutes.signIn);
    await settle(t);
    await t.tap(find.widgetWithText(VivButton, 'Iniciar sesión'));
    await settle(t);
    await expectLater(
      find.byType(VivensiaApp),
      matchesGoldenFile('goldens/auth_sign_in_validation_light.png'),
    );
  });
  testWidgets(
    'recuperar contraseña',
    (t) => shot(
      t,
      name: 'auth_forgot_password_light',
      route: AppRoutes.forgotPassword,
      signedOut: true,
    ),
  );
  testWidgets('onboarding', (t) async {
    await pumpApp(
      t,
      size: const Size(390, 844),
      locale: const Locale('es'),
      signedIn: true,
    );
    await expectLater(
      find.byType(VivensiaApp),
      matchesGoldenFile('goldens/profile_onboarding_light.png'),
    );
  });
  testWidgets('inicio con nombre', (t) async {
    await pumpApp(
      t,
      size: const Size(390, 844),
      locale: const Locale('es'),
      signedIn: true,
      profileName: 'Ana',
    );
    await expectLater(
      find.byType(VivensiaApp),
      matchesGoldenFile('goldens/home_signed_in_light.png'),
    );
  });
  testWidgets('mi perfil oscuro', (t) async {
    final c = await pumpApp(
      t,
      size: const Size(390, 844),
      locale: const Locale('es'),
      signedIn: true,
      profileName: 'Ana',
    );
    c.read(themeModeProvider.notifier).set(ThemeMode.dark);
    unawaited(c.read(appRouterProvider).push(AppRoutes.profile));
    await settle(t);
    await expectLater(
      find.byType(VivensiaApp),
      matchesGoldenFile('goldens/profile_edit_dark.png'),
    );
  });
  testWidgets(
    'mi familia',
    (t) => shot(
      t,
      name: 'family_light',
      route: AppRoutes.family,
      size: const Size(390, 1150),
    ),
  );
  testWidgets(
    'mi familia oscuro',
    (t) => shot(
      t,
      name: 'family_dark',
      route: AppRoutes.family,
      mode: ThemeMode.dark,
      size: const Size(390, 1150),
    ),
  );
  testWidgets(
    'nuevo hogar',
    (t) => shot(
      t,
      name: 'household_create_light',
      route: AppRoutes.householdCreate,
    ),
  );
  testWidgets(
    'unirse a un hogar',
    (t) =>
        shot(t, name: 'household_join_light', route: AppRoutes.householdJoin),
  );
  testWidgets(
    'tareas',
    (t) => shot(
      t,
      name: 'cleaning_light',
      route: AppRoutes.tasks,
      size: const Size(390, 1500),
    ),
  );
  testWidgets(
    'tareas oscuro',
    (t) => shot(
      t,
      name: 'cleaning_dark',
      route: AppRoutes.tasks,
      mode: ThemeMode.dark,
      size: const Size(390, 1500),
    ),
  );
  testWidgets(
    'habitación',
    (t) => shot(
      t,
      name: 'cleaning_room_light',
      route: AppRoutes.cleaningRoom('demo-bath'),
    ),
  );
  testWidgets(
    'compras',
    (t) => shot(
      t,
      name: 'shopping_light',
      route: AppRoutes.shopping,
      size: const Size(390, 1500),
    ),
  );
  testWidgets(
    'compras oscuro',
    (t) => shot(
      t,
      name: 'shopping_dark',
      route: AppRoutes.shopping,
      mode: ThemeMode.dark,
      size: const Size(390, 1500),
    ),
  );
  testWidgets(
    'tarjetas',
    (t) => shot(t, name: 'loyalty_cards_light', route: AppRoutes.loyaltyCards),
  );
  testWidgets(
    'finanzas',
    (t) => shot(
      t,
      name: 'finances_light',
      route: AppRoutes.finances,
      size: const Size(390, 1900),
    ),
  );
  testWidgets(
    'finanzas oscuro',
    (t) => shot(
      t,
      name: 'finances_dark',
      route: AppRoutes.finances,
      mode: ThemeMode.dark,
      size: const Size(390, 1900),
    ),
  );
  testWidgets(
    'saldos',
    (t) => shot(
      t,
      name: 'finance_balances_light',
      route: AppRoutes.financeBalances,
    ),
  );
  testWidgets(
    'recurrentes',
    (t) => shot(
      t,
      name: 'finance_recurring_light',
      route: AppRoutes.financeRecurring,
    ),
  );
  testWidgets(
    'cuentas',
    (t) => shot(
      t,
      name: 'finance_accounts_light',
      route: AppRoutes.financeAccounts,
    ),
  );
  testWidgets(
    'agenda',
    (t) => shot(
      t,
      name: 'agenda_light',
      route: AppRoutes.agenda,
      size: const Size(390, 1300),
    ),
  );
  testWidgets(
    'agenda oscuro',
    (t) => shot(
      t,
      name: 'agenda_dark',
      route: AppRoutes.agenda,
      mode: ThemeMode.dark,
      size: const Size(390, 1300),
    ),
  );
  testWidgets(
    'recetas',
    (t) => shot(t, name: 'recipes_light', route: AppRoutes.recipes),
  );
  testWidgets(
    'receta detalle',
    (t) => shot(
      t,
      name: 'recipe_detail_light',
      route: AppRoutes.recipe('demo-r-tortilla'),
      size: const Size(390, 1300),
    ),
  );
  testWidgets(
    'menú semanal oscuro',
    (t) => shot(
      t,
      name: 'meal_plan_dark',
      route: AppRoutes.mealPlan,
      mode: ThemeMode.dark,
      size: const Size(390, 1500),
    ),
  );
  testWidgets(
    'despensa',
    (t) => shot(
      t,
      name: 'pantry_light',
      route: AppRoutes.pantry,
      size: const Size(390, 1300),
    ),
  );
}
