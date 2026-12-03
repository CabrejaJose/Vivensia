import '../../../../core/utils/household_time.dart';
import '../../domain/calendar_rules.dart';
import '../../domain/entities/calendar_event.dart';
import '../../domain/repositories/calendar_repository.dart';

/// Calendario en memoria: modo demostración y pruebas.
class InMemoryCalendarRepository implements CalendarRepository {
  InMemoryCalendarRepository({this.userId = 'demo-user'});

  /// Agenda de ejemplo alrededor de "hoy" en la zona del hogar demo.
  factory InMemoryCalendarRepository.demo({DateTime Function()? clock}) {
    final repo = InMemoryCalendarRepository();
    final time = HouseholdTime('America/Santo_Domingo');
    final today = time.today((clock ?? DateTime.now)());
    const h = 'demo-household';
    DateTime at(int day, int hour, [int minute = 0]) => time.toUtc(
      DateTime(today.year, today.month, today.day + day, hour, minute),
    );

    void add(
      String id,
      String title,
      DateTime start,
      DateTime end, {
      EventCategory category = EventCategory.family,
      bool allDay = false,
      Recurrence recurrence = Recurrence.none,
      List<String> attendees = const [],
      String? location,
      int? reminder,
    }) {
      repo._events[id] = CalendarEvent(
        id: id,
        householdId: h,
        title: title,
        startsAt: start,
        endsAt: end,
        category: category,
        allDay: allDay,
        recurrence: recurrence,
        attendeeIds: attendees,
        location: location,
        reminderMinutes: reminder,
        createdBy: 'demo-user',
      );
    }

    add(
      'demo-ev-1',
      'Recoger paquete',
      at(0, 12),
      at(0, 12, 30),
      category: EventCategory.home,
    );
    add(
      'demo-ev-2',
      'Pediatra de Sofía',
      at(1, 16),
      at(1, 17),
      category: EventCategory.health,
      attendees: const ['demo-user', 'demo-sofia'],
      location: 'Centro médico',
      reminder: 60,
    );
    add(
      'demo-ev-3',
      'Clase de natación',
      at(-6, 17),
      at(-6, 18),
      category: EventCategory.school,
      recurrence: Recurrence.weekly,
      attendees: const ['demo-sofia'],
    );
    add(
      'demo-ev-4',
      'Reunión de padres',
      at(3, 18),
      at(3, 19, 30),
      category: EventCategory.school,
      attendees: const ['demo-user', 'demo-luis'],
    );
    add(
      'demo-ev-5',
      'Cumpleaños de la abuela',
      at(5, 0),
      at(6, 0),
      allDay: true,
      recurrence: Recurrence.yearly,
      reminder: 1440,
    );
    add(
      'demo-ev-6',
      'Cena con amigos',
      at(8, 20),
      at(8, 22),
      category: EventCategory.social,
    );
    return repo;
  }

  final String userId;
  final Map<String, CalendarEvent> _events = {};

  CalendarFailure? nextFailure;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  void _validate(CalendarEvent e) {
    final error = validateEventDraft(
      title: e.title,
      start: e.startsAt,
      end: e.endsAt,
    );
    if (error != null) throw CalendarFailure.invalidInput;
  }

  @override
  String? get currentUserId => userId;

  @override
  Future<List<CalendarEvent>> fetchEvents(String householdId) async {
    _check();
    return _events.values.where((e) => e.householdId == householdId).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  @override
  Future<void> createEvent(CalendarEvent e) async {
    _check();
    _validate(e);
    if (_events.containsKey(e.id)) throw CalendarFailure.invalidInput;
    _events[e.id] = CalendarEvent(
      id: e.id,
      householdId: e.householdId,
      title: e.title.trim(),
      notes: e.notes,
      location: e.location,
      category: e.category,
      startsAt: e.startsAt,
      endsAt: e.endsAt,
      allDay: e.allDay,
      recurrence: e.recurrence,
      recurrenceUntil: e.recurrenceUntil,
      reminderMinutes: e.reminderMinutes,
      attendeeIds: e.attendeeIds,
      createdBy: userId,
    );
  }

  @override
  Future<void> updateEvent(CalendarEvent e) async {
    _check();
    _validate(e);
    final old = _events[e.id];
    if (old == null) throw CalendarFailure.forbidden;
    _events[e.id] = CalendarEvent(
      id: e.id,
      householdId: old.householdId,
      title: e.title.trim(),
      notes: e.notes,
      location: e.location,
      category: e.category,
      startsAt: e.startsAt,
      endsAt: e.endsAt,
      allDay: e.allDay,
      recurrence: e.recurrence,
      recurrenceUntil: e.recurrenceUntil,
      reminderMinutes: e.reminderMinutes,
      attendeeIds: e.attendeeIds,
      createdBy: old.createdBy,
    );
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    _check();
    _events.remove(eventId);
  }
}
