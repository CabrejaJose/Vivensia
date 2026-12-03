import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/money.dart';
import '../../domain/entities/maintenance.dart';
import '../../domain/repositories/maintenance_repository.dart';

/// Mantenimiento en Supabase. RLS limita todo al hogar del usuario.
class SupabaseMaintenanceRepository implements MaintenanceRepository {
  SupabaseMaintenanceRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on MaintenanceFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' || 'PGRST116' => MaintenanceFailure.forbidden,
        '23514' ||
        '23503' ||
        '23505' ||
        '22P02' ||
        '22008' => MaintenanceFailure.invalidInput,
        _ => MaintenanceFailure.unexpected,
      };
    } on SocketException {
      throw MaintenanceFailure.network;
    } on TimeoutException {
      throw MaintenanceFailure.network;
    } catch (_) {
      throw MaintenanceFailure.unexpected;
    }
  }

  static String? _date(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime? _parseDate(Object? v) =>
      v == null ? null : DateTime.parse(v as String);

  static HomeAsset _asset(Map<String, dynamic> r) => HomeAsset(
    id: r['id'] as String,
    householdId: r['household_id'] as String,
    name: r['name'] as String,
    category:
        AssetCategory.values.asNameMap()[r['category']] ?? AssetCategory.other,
    brand: r['brand'] as String?,
    model: r['model'] as String?,
    purchasedOn: _parseDate(r['purchased_on']),
    warrantyUntil: _parseDate(r['warranty_until']),
    notes: r['notes'] as String?,
  );

  static MaintenanceTask _task(Map<String, dynamic> r) => MaintenanceTask(
    id: r['id'] as String,
    householdId: r['household_id'] as String,
    title: r['title'] as String,
    firstDueOn: _parseDate(r['first_due_on'])!,
    assetId: r['asset_id'] as String?,
    intervalMonths: r['interval_months'] as int?,
    lastDoneOn: _parseDate(r['last_done_on']),
    notes: r['notes'] as String?,
  );

  @override
  Future<List<HomeAsset>> fetchAssets(String householdId) => _guard(() async {
    final rows = await _client
        .from('home_assets')
        .select()
        .eq('household_id', householdId)
        .order('name');
    return rows.map(_asset).toList();
  });

  @override
  Future<void> saveAsset(HomeAsset a, {required bool isNew}) =>
      _guard(() async {
        final fields = {
          'name': a.name.trim(),
          'category': a.category.name,
          'brand': a.brand,
          'model': a.model,
          'purchased_on': _date(a.purchasedOn),
          'warranty_until': _date(a.warrantyUntil),
          'notes': a.notes,
        };
        if (isNew) {
          await _client.from('home_assets').insert({
            'id': a.id,
            'household_id': a.householdId,
            ...fields,
          });
        } else {
          await _client.from('home_assets').update(fields).eq('id', a.id);
        }
      });

  @override
  Future<void> deleteAsset(String assetId) => _guard(() async {
    await _client.from('home_assets').delete().eq('id', assetId);
  });

  @override
  Future<List<MaintenanceTask>> fetchTasks(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('maintenance_tasks')
            .select()
            .eq('household_id', householdId)
            .order('title');
        return rows.map(_task).toList();
      });

  @override
  Future<void> saveTask(MaintenanceTask t, {required bool isNew}) =>
      _guard(() async {
        // `last_done_on` lo mantiene el servidor: nunca se envía.
        final fields = {
          'asset_id': t.assetId,
          'title': t.title.trim(),
          'interval_months': t.intervalMonths,
          'first_due_on': _date(t.firstDueOn),
          'notes': t.notes,
        };
        if (isNew) {
          await _client.from('maintenance_tasks').insert({
            'id': t.id,
            'household_id': t.householdId,
            ...fields,
          });
        } else {
          await _client.from('maintenance_tasks').update(fields).eq('id', t.id);
        }
      });

  @override
  Future<void> deleteTask(String taskId) => _guard(() async {
    await _client.from('maintenance_tasks').delete().eq('id', taskId);
  });

  @override
  Future<List<MaintenanceLog>> fetchLogs(String householdId, String taskId) =>
      _guard(() async {
        final rows = await _client
            .from('maintenance_logs')
            .select('id, task_id, done_on, cost, note, done_by')
            .eq('household_id', householdId)
            .eq('task_id', taskId)
            .order('done_on', ascending: false);
        return [
          for (final r in rows)
            MaintenanceLog(
              id: r['id'] as String,
              taskId: r['task_id'] as String,
              doneOn: _parseDate(r['done_on'])!,
              costCents: Money.centsFrom(r['cost']),
              note: r['note'] as String?,
              doneBy: r['done_by'] as String?,
            ),
        ];
      });

  @override
  Future<void> logDone(String householdId, MaintenanceLog log) =>
      _guard(() async {
        final cents = log.costCents;
        await _client.from('maintenance_logs').insert({
          'id': log.id,
          'household_id': householdId,
          'task_id': log.taskId,
          'done_on': _date(log.doneOn),
          // Importe exacto como texto decimal (sin `double`).
          'cost': cents == null ? null : Money(cents, 'XXX').toDecimalString(),
          'note': log.note,
        });
      });

  @override
  Future<void> deleteLog(String logId) => _guard(() async {
    await _client.from('maintenance_logs').delete().eq('id', logId);
  });
}
