import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/notification_preferences.dart';
import '../../domain/repositories/settings_repository.dart';

/// Preferencias de notificaciones en Supabase (RLS por `user_id`).
class SupabaseSettingsRepository implements SettingsRepository {
  SupabaseSettingsRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SettingsFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw e.code == '42501'
          ? SettingsFailure.forbidden
          : SettingsFailure.unexpected;
    } on SocketException {
      throw SettingsFailure.network;
    } on TimeoutException {
      throw SettingsFailure.network;
    } catch (_) {
      throw SettingsFailure.unexpected;
    }
  }

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw SettingsFailure.forbidden;
    return id;
  }

  @override
  Future<NotificationPreferences> fetchNotificationPreferences() =>
      _guard(() async {
        final row = await _client
            .from('notification_preferences')
            .select()
            .eq('user_id', _uid)
            .maybeSingle();
        if (row == null) return const NotificationPreferences();
        return NotificationPreferences(
          cleaningReminders: row['cleaning_reminders'] as bool? ?? true,
          calendarReminders: row['calendar_reminders'] as bool? ?? true,
          pantryExpiryAlerts: row['pantry_expiry_alerts'] as bool? ?? true,
          maintenanceReminders: row['maintenance_reminders'] as bool? ?? true,
          documentExpiryAlerts: row['document_expiry_alerts'] as bool? ?? true,
          quietHoursStart: row['quiet_hours_start'] as int?,
          quietHoursEnd: row['quiet_hours_end'] as int?,
        );
      });

  @override
  Future<void> saveNotificationPreferences(NotificationPreferences p) =>
      _guard(() async {
        await _client.from('notification_preferences').upsert({
          'user_id': _uid,
          'cleaning_reminders': p.cleaningReminders,
          'calendar_reminders': p.calendarReminders,
          'pantry_expiry_alerts': p.pantryExpiryAlerts,
          'maintenance_reminders': p.maintenanceReminders,
          'document_expiry_alerts': p.documentExpiryAlerts,
          'quiet_hours_start': p.quietHoursStart,
          'quiet_hours_end': p.quietHoursEnd,
        });
      });
}
