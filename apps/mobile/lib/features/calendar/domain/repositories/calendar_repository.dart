import '../entities/calendar_event.dart';

enum CalendarFailure implements Exception {
  network,
  forbidden,
  invalidInput,
  unexpected,
}

/// Calendario del hogar. Lanzan [CalendarFailure].
abstract interface class CalendarRepository {
  String? get currentUserId;

  Future<List<CalendarEvent>> fetchEvents(String householdId);

  /// Crea un evento con id generado en el cliente (idempotente).
  Future<void> createEvent(CalendarEvent event);
  Future<void> updateEvent(CalendarEvent event);
  Future<void> deleteEvent(String eventId);
}
