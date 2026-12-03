import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/core/utils/household_time.dart';
import 'package:vivensia/features/calendar/domain/calendar_rules.dart';
import 'package:vivensia/features/calendar/domain/entities/calendar_event.dart';

CalendarEvent ev(
  DateTime start,
  DateTime end, {
  Recurrence recurrence = Recurrence.none,
  DateTime? until,
  bool allDay = false,
  String id = 'e',
}) => CalendarEvent(
  id: id,
  householdId: 'h',
  title: id,
  startsAt: start,
  endsAt: end,
  recurrence: recurrence,
  recurrenceUntil: until,
  allDay: allDay,
);

// En estas pruebas la "hora del hogar" es la propia hora de pared.
DateTime same(DateTime d) => d;

void main() {
  test('monthGrid: 42 días desde el lunes de la primera semana', () {
    final grid = monthGrid(DateTime(2026, 11));
    expect(grid, hasLength(42));
    expect(grid.first, DateTime(2026, 10, 26));
    expect(grid.first.weekday, DateTime.monday);
    expect(grid, contains(DateTime(2026, 11, 30)));
  });

  test('nthOccurrence mensual ajusta al fin de mes sin perder el día', () {
    final start = DateTime(2027, 1, 31, 9);
    expect(
      nthOccurrence(start, Recurrence.monthly, 1),
      DateTime(2027, 2, 28, 9),
    );
    expect(
      nthOccurrence(start, Recurrence.monthly, 2),
      DateTime(2027, 3, 31, 9),
    );
    expect(
      nthOccurrence(DateTime(2028, 2, 29), Recurrence.yearly, 1),
      DateTime(2029, 2, 28),
    );
  });

  test('una serie semanal se expande y respeta su fin', () {
    final e = ev(
      DateTime(2026, 11, 18, 17),
      DateTime(2026, 11, 18, 18),
      recurrence: Recurrence.weekly,
    );
    final nov = occurrencesBetween(
      [e],
      DateTime(2026, 11),
      DateTime(2026, 12),
      same,
    );
    expect(nov.map((o) => o.start.day), [18, 25]);
    final limited = ev(
      DateTime(2026, 11, 18, 17),
      DateTime(2026, 11, 18, 18),
      recurrence: Recurrence.weekly,
      until: DateTime(2026, 11, 24),
    );
    expect(
      occurrencesBetween(
        [limited],
        DateTime(2026, 11),
        DateTime(2026, 12),
        same,
      ),
      hasLength(1),
    );
  });

  test('una serie diaria antigua aparece una sola vez en el día pedido', () {
    final e = ev(
      DateTime(2020, 3, 1, 8),
      DateTime(2020, 3, 1, 9),
      recurrence: Recurrence.daily,
    );
    final day = occurrencesOn([e], DateTime(2026, 11, 24), same);
    expect(day, hasLength(1));
    expect(day.single.start, DateTime(2026, 11, 24, 8));
  });

  test('countByDay: eventos de varios días y de todo el día', () {
    final trip = ev(
      DateTime(2026, 11, 27, 18),
      DateTime(2026, 11, 29, 10),
      id: 'viaje',
    );
    final bday = ev(
      DateTime(2026, 11, 30),
      DateTime(2026, 12),
      allDay: true,
      id: 'cumple',
    );
    final counts = countByDay(
      [trip, bday],
      DateTime(2026, 11, 26),
      DateTime(2026, 12, 3),
      same,
    );
    expect(counts, {
      DateTime(2026, 11, 27): 1,
      DateTime(2026, 11, 28): 1,
      DateTime(2026, 11, 29): 1,
      DateTime(2026, 11, 30): 1,
    });
  });

  test('los de todo el día van primero; luego por hora', () {
    final a = ev(
      DateTime(2026, 11, 24, 15),
      DateTime(2026, 11, 24, 16),
      id: 'a',
    );
    final b = ev(
      DateTime(2026, 11, 24, 9),
      DateTime(2026, 11, 24, 10),
      id: 'b',
    );
    final c = ev(
      DateTime(2026, 11, 24),
      DateTime(2026, 11, 25),
      allDay: true,
      id: 'c',
    );
    expect(
      occurrencesOn(
        [a, b, c],
        DateTime(2026, 11, 24),
        same,
      ).map((o) => o.event.id),
      ['c', 'b', 'a'],
    );
  });

  test('validateEventDraft', () {
    final t = DateTime(2026, 11, 24, 9);
    expect(
      validateEventDraft(title: ' ', start: t, end: t),
      EventDraftError.titleRequired,
    );
    expect(
      validateEventDraft(
        title: 'x',
        start: t,
        end: t.subtract(const Duration(minutes: 1)),
      ),
      EventDraftError.endBeforeStart,
    );
    expect(
      validateEventDraft(title: 'x' * 121, start: t, end: t),
      EventDraftError.titleTooLong,
    );
    expect(validateEventDraft(title: 'Cena', start: t, end: t), isNull);
  });

  group('HouseholdTime', () {
    test('convierte entre la hora del hogar y UTC', () {
      final sd = HouseholdTime('America/Santo_Domingo');
      expect(
        sd.toUtc(DateTime(2026, 11, 24, 12)),
        DateTime.utc(2026, 11, 24, 16),
      );
      expect(
        sd.toLocal(DateTime.utc(2026, 11, 24, 2)),
        DateTime(2026, 11, 23, 22),
      );
      expect(sd.today(DateTime.utc(2026, 11, 24, 2)), DateTime(2026, 11, 23));
    });

    test('respeta el horario de verano', () {
      final madrid = HouseholdTime('Europe/Madrid');
      expect(
        madrid.toLocal(DateTime.utc(2026, 7, 1, 10)),
        DateTime(2026, 7, 1, 12),
      );
      expect(
        madrid.toLocal(DateTime.utc(2026, 12, 1, 10)),
        DateTime(2026, 12, 1, 11),
      );
    });

    test('una zona desconocida usa UTC', () {
      expect(
        HouseholdTime('Marte/Olympus').toUtc(DateTime(2026, 1, 1, 8)),
        DateTime.utc(2026, 1, 1, 8),
      );
    });
  });
}
