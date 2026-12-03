import 'entities/calendar_event.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Primer día (lunes) de la semana de [day].
DateTime startOfWeek(DateTime day) =>
    dateOnly(day).subtract(Duration(days: day.weekday - DateTime.monday));

/// Las 6 semanas (42 días, de lunes a domingo) que muestra la vista de mes.
List<DateTime> monthGrid(DateTime month) {
  final first = startOfWeek(DateTime(month.year, month.month));
  return [
    for (var i = 0; i < 42; i++)
      DateTime(first.year, first.month, first.day + i),
  ];
}

DateTime _addMonthsClamped(DateTime d, int months) {
  final target = DateTime(d.year, d.month + months);
  final lastDay = DateTime(target.year, target.month + 1, 0).day;
  return DateTime(
    target.year,
    target.month,
    d.day > lastDay ? lastDay : d.day,
    d.hour,
    d.minute,
  );
}

/// n-ésima repetición a partir del inicio (hora de pared, mantiene la hora
/// aunque cambie el horario de verano). Mensual/anual ajustan al fin de mes.
DateTime nthOccurrence(DateTime start, Recurrence r, int n) => switch (r) {
  Recurrence.none => start,
  Recurrence.daily => DateTime(
    start.year,
    start.month,
    start.day + n,
    start.hour,
    start.minute,
  ),
  Recurrence.weekly => DateTime(
    start.year,
    start.month,
    start.day + 7 * n,
    start.hour,
    start.minute,
  ),
  Recurrence.monthly => _addMonthsClamped(start, n),
  Recurrence.yearly => _addMonthsClamped(start, 12 * n),
};

/// Apariciones de los eventos que se solapan con los días [from, to)
/// (hora de pared). [toLocal] convierte instantes a la hora del hogar.
List<Occurrence> occurrencesBetween(
  Iterable<CalendarEvent> events,
  DateTime from,
  DateTime to,
  DateTime Function(DateTime instant) toLocal,
) {
  final result = <Occurrence>[];
  for (final e in events) {
    final start = toLocal(e.startsAt);
    final duration = toLocal(e.endsAt).difference(start);
    final until = e.recurrenceUntil == null
        ? null
        : DateTime(
            e.recurrenceUntil!.year,
            e.recurrenceUntil!.month,
            e.recurrenceUntil!.day + 1,
          );
    // Salta repeticiones anteriores al rango sin recorrerlas una a una.
    var n = switch (e.recurrence) {
      Recurrence.daily => from.difference(start).inDays - duration.inDays - 1,
      Recurrence.weekly =>
        (from.difference(start).inDays - duration.inDays) ~/ 7 - 1,
      Recurrence.monthly =>
        (from.year - start.year) * 12 + from.month - start.month - 2,
      Recurrence.yearly => from.year - start.year - 1,
      Recurrence.none => 0,
    };
    if (n < 0) n = 0;
    for (var guard = 0; guard < 500; guard++, n++) {
      final s = nthOccurrence(start, e.recurrence, n);
      if (!s.isBefore(to)) break;
      if (until != null && !s.isBefore(until)) break;
      final end = s.add(duration);
      // Un evento que termina justo a medianoche no ocupa el día siguiente.
      final overlaps = end.isAfter(from) || (end == s && !s.isBefore(from));
      if (overlaps) result.add(Occurrence(e, s, end));
      if (e.recurrence == Recurrence.none) break;
    }
  }
  result.sort((a, b) {
    if (a.event.allDay != b.event.allDay) return a.event.allDay ? -1 : 1;
    return a.start.compareTo(b.start);
  });
  return result;
}

/// Apariciones de un día concreto.
List<Occurrence> occurrencesOn(
  Iterable<CalendarEvent> events,
  DateTime day,
  DateTime Function(DateTime instant) toLocal,
) {
  final d = dateOnly(day);
  return occurrencesBetween(
    events,
    d,
    DateTime(d.year, d.month, d.day + 1),
    toLocal,
  );
}

/// Número de apariciones por día en un rango (para los puntos del calendario).
Map<DateTime, int> countByDay(
  Iterable<CalendarEvent> events,
  DateTime from,
  DateTime to,
  DateTime Function(DateTime instant) toLocal,
) {
  final counts = <DateTime, int>{};
  for (final o in occurrencesBetween(events, from, to, toLocal)) {
    var day = dateOnly(o.start);
    final last = o.end.isAfter(o.start)
        ? dateOnly(o.end.subtract(const Duration(microseconds: 1)))
        : day;
    while (!day.isAfter(last)) {
      if (!day.isBefore(from) && day.isBefore(to)) {
        counts[day] = (counts[day] ?? 0) + 1;
      }
      day = DateTime(day.year, day.month, day.day + 1);
    }
  }
  return counts;
}

/// Validación de un borrador (hora de pared).
enum EventDraftError { titleRequired, titleTooLong, endBeforeStart }

EventDraftError? validateEventDraft({
  required String title,
  required DateTime start,
  required DateTime end,
}) {
  final t = title.trim();
  if (t.isEmpty) return EventDraftError.titleRequired;
  if (t.length > 120) return EventDraftError.titleTooLong;
  if (end.isBefore(start)) return EventDraftError.endBeforeStart;
  return null;
}
