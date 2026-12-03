import '../../domain/entities/notification_preferences.dart';
import '../../domain/repositories/settings_repository.dart';

/// Preferencias en memoria: modo demostración y pruebas.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({NotificationPreferences? initial})
    : _prefs = initial ?? const NotificationPreferences();

  NotificationPreferences _prefs;
  SettingsFailure? nextFailure;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  @override
  Future<NotificationPreferences> fetchNotificationPreferences() async {
    _check();
    return _prefs;
  }

  @override
  Future<void> saveNotificationPreferences(
    NotificationPreferences prefs,
  ) async {
    _check();
    _prefs = prefs;
  }
}
