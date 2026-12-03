enum EventCategory { family, school, health, work, home, social, other }

enum Recurrence { none, daily, weekly, monthly, yearly }

/// Evento del calendario del hogar. [startsAt] y [endsAt] son instantes UTC;
/// la app los muestra en la zona horaria del hogar.
class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.householdId,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    this.notes,
    this.location,
    this.category = EventCategory.family,
    this.allDay = false,
    this.recurrence = Recurrence.none,
    this.recurrenceUntil,
    this.reminderMinutes,
    this.attendeeIds = const [],
    this.createdBy,
  });

  final String id;
  final String householdId;
  final String title;
  final String? notes;
  final String? location;
  final EventCategory category;
  final DateTime startsAt;
  final DateTime endsAt;
  final bool allDay;
  final Recurrence recurrence;

  /// Último día (inclusive, hora de pared del hogar) en que se repite.
  final DateTime? recurrenceUntil;

  /// Minutos antes del inicio para el recordatorio push (preparado).
  final int? reminderMinutes;

  /// Vacío = es para todo el hogar.
  final List<String> attendeeIds;
  final String? createdBy;
}

/// Aparición concreta de un evento (hora de pared del hogar).
class Occurrence {
  const Occurrence(this.event, this.start, this.end);

  final CalendarEvent event;
  final DateTime start;
  final DateTime end;
}
