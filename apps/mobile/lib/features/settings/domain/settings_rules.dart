import 'entities/notification_preferences.dart';

/// Indica si la hora [hour] (0..23) cae dentro del horario de silencio.
bool isInQuietHours(NotificationPreferences prefs, int hour) {
  final start = prefs.quietHoursStart;
  final end = prefs.quietHoursEnd;
  if (start == null || end == null || hour < 0 || hour > 23) return false;
  if (start == end) return false;
  if (start < end) return hour >= start && hour < end;
  // Rango que cruza medianoche (p. ej. 22:00 → 08:00).
  return hour >= start || hour < end;
}

/// Número de categorías de avisos activas (0..5).
int activeAlertCategoriesCount(NotificationPreferences prefs) => [
  prefs.cleaningReminders,
  prefs.calendarReminders,
  prefs.pantryExpiryAlerts,
  prefs.maintenanceReminders,
  prefs.documentExpiryAlerts,
].where((v) => v).length;
