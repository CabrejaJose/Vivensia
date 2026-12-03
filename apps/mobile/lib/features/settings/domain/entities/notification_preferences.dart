/// Preferencias de notificaciones del usuario (preparado para servicio push).
class NotificationPreferences {
  const NotificationPreferences({
    this.cleaningReminders = true,
    this.calendarReminders = true,
    this.pantryExpiryAlerts = true,
    this.maintenanceReminders = true,
    this.documentExpiryAlerts = true,
    this.quietHoursStart = 22,
    this.quietHoursEnd = 8,
  });

  final bool cleaningReminders;
  final bool calendarReminders;
  final bool pantryExpiryAlerts;
  final bool maintenanceReminders;
  final bool documentExpiryAlerts;
  final int? quietHoursStart;
  final int? quietHoursEnd;

  bool get hasQuietHours => quietHoursStart != null && quietHoursEnd != null;

  NotificationPreferences copyWith({
    bool? cleaningReminders,
    bool? calendarReminders,
    bool? pantryExpiryAlerts,
    bool? maintenanceReminders,
    bool? documentExpiryAlerts,
    int? quietHoursStart,
    int? quietHoursEnd,
    bool clearQuietHours = false,
  }) => NotificationPreferences(
    cleaningReminders: cleaningReminders ?? this.cleaningReminders,
    calendarReminders: calendarReminders ?? this.calendarReminders,
    pantryExpiryAlerts: pantryExpiryAlerts ?? this.pantryExpiryAlerts,
    maintenanceReminders: maintenanceReminders ?? this.maintenanceReminders,
    documentExpiryAlerts: documentExpiryAlerts ?? this.documentExpiryAlerts,
    quietHoursStart: clearQuietHours
        ? null
        : (quietHoursStart ?? this.quietHoursStart),
    quietHoursEnd: clearQuietHours
        ? null
        : (quietHoursEnd ?? this.quietHoursEnd),
  );
}
