import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vivensia/app/router/app_router.dart';
import 'package:vivensia/app/router/app_routes.dart';
import 'package:vivensia/features/settings/application/settings_providers.dart';
import 'package:vivensia/features/settings/data/repositories/in_memory_settings_repository.dart';
import 'package:vivensia/features/settings/domain/entities/notification_preferences.dart';
import 'package:vivensia/features/settings/domain/settings_rules.dart';
import 'package:vivensia/features/settings/presentation/screens/notifications_screen.dart';
import 'package:vivensia/features/settings/presentation/screens/settings_screen.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('settings_rules', () {
    test('isInQuietHours maneja rangos nocturnos que cruzan medianoche', () {
      const prefs = NotificationPreferences(
        quietHoursStart: 22,
        quietHoursEnd: 8,
      );
      expect(isInQuietHours(prefs, 23), isTrue);
      expect(isInQuietHours(prefs, 3), isTrue);
      expect(isInQuietHours(prefs, 8), isFalse);
      expect(isInQuietHours(prefs, 14), isFalse);
      expect(
        isInQuietHours(prefs.copyWith(clearQuietHours: true), 23),
        isFalse,
      );
      expect(activeAlertCategoriesCount(prefs), 5);
    });
  });

  group('Configuración y notificaciones', () {
    testWidgets('abre Configuración, navega a Notificaciones y guarda cambios', (
      tester,
    ) async {
      final repo = InMemorySettingsRepository();
      await pumpVivensiaApp(
        tester,
        size: const Size(420, 1200),
        overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
      );
      containerOf(tester).read(appRouterProvider).go(AppRoutes.settings);
      await settle(tester);

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('0.1.0 · com.vivensia.app'), findsOneWidget);

      await tapInScreen<SettingsScreen>(tester, 'Notificaciones');
      expect(find.byType(NotificationsScreen), findsOneWidget);

      // Desactivar recordatorios de limpieza y cambiar horario de silencio.
      await tester.tap(find.text('Tareas de limpieza'));
      await settle(tester);
      await tester.tap(find.text('Sin silencio'));
      await settle(tester);

      final saved = await repo.fetchNotificationPreferences();
      expect(saved.cleaningReminders, isFalse);
      expect(saved.hasQuietHours, isFalse);
    });
  });
}
