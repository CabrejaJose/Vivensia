import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/in_memory_settings_repository.dart';
import '../domain/entities/notification_preferences.dart';
import '../domain/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (_) => InMemorySettingsRepository(),
);

final notificationPreferencesProvider = FutureProvider<NotificationPreferences>(
  (ref) => ref.watch(settingsRepositoryProvider).fetchNotificationPreferences(),
  retry: (retryCount, error) => null,
);

/// Acciones de configuración y notificaciones. Lanzan [SettingsFailure].
class SettingsActions {
  SettingsActions(this._ref);

  final Ref _ref;

  Future<void> saveNotifications(NotificationPreferences prefs) async {
    await _ref
        .read(settingsRepositoryProvider)
        .saveNotificationPreferences(prefs);
    _ref.invalidate(notificationPreferencesProvider);
  }
}

final settingsActionsProvider = Provider<SettingsActions>(SettingsActions.new);
