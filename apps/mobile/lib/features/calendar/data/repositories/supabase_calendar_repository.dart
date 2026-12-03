import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/calendar_event.dart';
import '../../domain/repositories/calendar_repository.dart';

/// Calendario en Supabase. RLS limita los eventos al hogar del usuario.
class SupabaseCalendarRepository implements CalendarRepository {
  SupabaseCalendarRepository(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on CalendarFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' || 'PGRST116' => CalendarFailure.forbidden,
        '23514' ||
        '23503' ||
        '23505' ||
        '22P02' ||
        '22008' => CalendarFailure.invalidInput,
        _ => CalendarFailure.unexpected,
      };
    } on SocketException {
      throw CalendarFailure.network;
    } on TimeoutException {
      throw CalendarFailure.network;
    } catch (_) {
      throw CalendarFailure.unexpected;
    }
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static CalendarEvent _event(Map<String, dynamic> r) => CalendarEvent(
    id: r['id'] as String,
    householdId: r['household_id'] as String,
    title: r['title'] as String,
    notes: r['notes'] as String?,
    location: r['location'] as String?,
    category:
        EventCategory.values.asNameMap()[r['category']] ?? EventCategory.other,
    startsAt: DateTime.parse(r['starts_at'] as String).toUtc(),
    endsAt: DateTime.parse(r['ends_at'] as String).toUtc(),
    allDay: r['all_day'] as bool? ?? false,
    recurrence:
        Recurrence.values.asNameMap()[r['recurrence']] ?? Recurrence.none,
    recurrenceUntil: r['recurrence_until'] == null
        ? null
        : DateTime.parse(r['recurrence_until'] as String),
    reminderMinutes: r['reminder_minutes'] as int?,
    createdBy: r['created_by'] as String?,
    attendeeIds: [
      for (final a
          in (r['calendar_event_attendees'] as List<dynamic>? ?? const []))
        (a as Map<String, dynamic>)['user_id'] as String,
    ],
  );

  static Map<String, dynamic> _fields(CalendarEvent e) => {
    'title': e.title.trim(),
    'notes': e.notes,
    'location': e.location,
    'category': e.category.name,
    'starts_at': e.startsAt.toUtc().toIso8601String(),
    'ends_at': e.endsAt.toUtc().toIso8601String(),
    'all_day': e.allDay,
    'recurrence': e.recurrence.name,
    'recurrence_until': e.recurrenceUntil == null
        ? null
        : _date(e.recurrenceUntil!),
    'reminder_minutes': e.reminderMinutes,
  };

  Future<void> _replaceAttendees(CalendarEvent e) async {
    await _client
        .from('calendar_event_attendees')
        .delete()
        .eq('event_id', e.id);
    if (e.attendeeIds.isEmpty) return;
    await _client.from('calendar_event_attendees').insert([
      for (final u in e.attendeeIds)
        {'event_id': e.id, 'household_id': e.householdId, 'user_id': u},
    ]);
  }

  @override
  Future<List<CalendarEvent>> fetchEvents(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('calendar_events')
            .select('*, calendar_event_attendees(user_id)')
            .eq('household_id', householdId)
            .order('starts_at');
        return rows.map(_event).toList();
      });

  @override
  Future<void> createEvent(CalendarEvent e) => _guard(() async {
    await _client.from('calendar_events').insert({
      'id': e.id,
      'household_id': e.householdId,
      ..._fields(e),
    });
    await _replaceAttendees(e);
  });

  @override
  Future<void> updateEvent(CalendarEvent e) => _guard(() async {
    await _client.from('calendar_events').update(_fields(e)).eq('id', e.id);
    await _replaceAttendees(e);
  });

  @override
  Future<void> deleteEvent(String eventId) => _guard(() async {
    await _client.from('calendar_events').delete().eq('id', eventId);
  });
}
