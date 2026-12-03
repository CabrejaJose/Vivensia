import '../entities/notification_preferences.dart';

enum SettingsFailure implements Exception { network, forbidden, unexpected }

/// Preferencias de notificaciones del usuario actual. Lanzan [SettingsFailure].
abstract interface class SettingsRepository {
  Future<NotificationPreferences> fetchNotificationPreferences();
  Future<void> saveNotificationPreferences(NotificationPreferences prefs);
}
