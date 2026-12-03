import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/household_time.dart';
import '../../../core/utils/ids.dart';
import '../../households/application/household_providers.dart';
import '../data/repositories/in_memory_calendar_repository.dart';
import '../domain/calendar_rules.dart';
import '../domain/entities/calendar_event.dart';
import '../domain/repositories/calendar_repository.dart';

final calendarRepositoryProvider = Provider<CalendarRepository>(
  (ref) => InMemoryCalendarRepository.demo(clock: ref.read(clockProvider)),
);

/// Zona horaria del hogar activo (UTC si no hay hogar).
final householdTimeProvider = Provider<HouseholdTime>(
  (ref) => HouseholdTime(ref.watch(activeHouseholdProvider)?.timeZone ?? 'UTC'),
);

/// Hoy en la zona horaria del hogar.
final calendarTodayProvider = Provider<DateTime>(
  (ref) => ref.watch(householdTimeProvider).today(ref.watch(clockProvider)()),
);

enum CalendarView { month, week }

class CalendarViewController extends Notifier<CalendarView> {
  @override
  CalendarView build() => CalendarView.month;

  // ignore: use_setters_to_change_properties
  void set(CalendarView v) => state = v;
}

final calendarViewProvider =
    NotifierProvider<CalendarViewController, CalendarView>(
      CalendarViewController.new,
    );

/// Día seleccionado (hora de pared del hogar).
class SelectedDayController extends Notifier<DateTime> {
  @override
  DateTime build() => ref.watch(calendarTodayProvider);

  void select(DateTime day) => state = dateOnly(day);
  void today() => state = ref.read(calendarTodayProvider);

  /// Avanza o retrocede un mes o una semana según la vista.
  void shift(int delta) {
    if (ref.read(calendarViewProvider) == CalendarView.week) {
      state = DateTime(state.year, state.month, state.day + 7 * delta);
    } else {
      final target = DateTime(state.year, state.month + delta);
      final last = DateTime(target.year, target.month + 1, 0).day;
      state = DateTime(
        target.year,
        target.month,
        state.day > last ? last : state.day,
      );
    }
  }
}

final selectedDayProvider = NotifierProvider<SelectedDayController, DateTime>(
  SelectedDayController.new,
);

final calendarEventsProvider = FutureProvider<List<CalendarEvent>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(calendarRepositoryProvider).fetchEvents(household.id);
}, retry: (retryCount, error) => null);

/// Eventos de hoy (para el inicio).
final todayEventCountProvider = Provider<int?>((ref) {
  final events = ref.watch(calendarEventsProvider).value;
  if (events == null) return null;
  return occurrencesOn(
    events,
    ref.watch(calendarTodayProvider),
    ref.watch(householdTimeProvider).toLocal,
  ).length;
});

/// Datos de un evento tal como los edita el usuario (hora de pared).
class EventDraft {
  const EventDraft({
    required this.title,
    required this.start,
    required this.end,
    this.allDay = false,
    this.category = EventCategory.family,
    this.recurrence = Recurrence.none,
    this.reminderMinutes,
    this.attendeeIds = const [],
    this.location,
    this.notes,
  });

  final String title;
  final DateTime start;
  final DateTime end;
  final bool allDay;
  final EventCategory category;
  final Recurrence recurrence;
  final int? reminderMinutes;
  final List<String> attendeeIds;
  final String? location;
  final String? notes;
}

/// Casos de uso del calendario. Lanzan [CalendarFailure].
class CalendarActions {
  CalendarActions(this._ref);

  final Ref _ref;

  CalendarRepository get _repo => _ref.read(calendarRepositoryProvider);

  String? _clean(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

  CalendarEvent _toEvent(String id, String householdId, EventDraft d) {
    final time = _ref.read(householdTimeProvider);
    final start = d.allDay ? dateOnly(d.start) : d.start;
    final end = d.allDay
        ? DateTime(d.end.year, d.end.month, d.end.day + 1)
        : d.end;
    return CalendarEvent(
      id: id,
      householdId: householdId,
      title: d.title.trim(),
      startsAt: time.toUtc(start),
      endsAt: time.toUtc(end),
      allDay: d.allDay,
      category: d.category,
      recurrence: d.recurrence,
      reminderMinutes: d.reminderMinutes,
      attendeeIds: d.attendeeIds,
      location: _clean(d.location),
      notes: _clean(d.notes),
    );
  }

  Future<void> create(EventDraft d) async {
    final household = _ref.read(activeHouseholdProvider);
    if (household == null) throw CalendarFailure.forbidden;
    await _repo.createEvent(_toEvent(newUuid(), household.id, d));
    _ref.invalidate(calendarEventsProvider);
  }

  Future<void> update(CalendarEvent original, EventDraft d) async {
    await _repo.updateEvent(_toEvent(original.id, original.householdId, d));
    _ref.invalidate(calendarEventsProvider);
  }

  Future<void> delete(String id) async {
    await _repo.deleteEvent(id);
    _ref.invalidate(calendarEventsProvider);
  }
}

final calendarActionsProvider = Provider<CalendarActions>(CalendarActions.new);
