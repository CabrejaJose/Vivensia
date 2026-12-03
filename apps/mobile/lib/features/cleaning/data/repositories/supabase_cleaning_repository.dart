import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/cleaning.dart';
import '../../domain/repositories/cleaning_repository.dart';

/// Limpieza en Supabase (`rooms`, `cleaning_tasks`, `task_completions`).
class SupabaseCleaningRepository implements CleaningRepository {
  SupabaseCleaningRepository(this._client);

  final SupabaseClient _client;

  static const _taskColumns =
      'id, household_id, room_id, name, frequency_days, effort, assignee_id, '
      'rotate_assignee, last_completed_at, created_at';

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on CleaningFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' || 'PGRST116' => CleaningFailure.forbidden,
        '23514' || '23503' || '22P02' => CleaningFailure.invalidInput,
        _ => CleaningFailure.unexpected,
      };
    } on SocketException {
      throw CleaningFailure.network;
    } on TimeoutException {
      throw CleaningFailure.network;
    } catch (_) {
      throw CleaningFailure.unexpected;
    }
  }

  static Room _room(Map<String, dynamic> r) => Room(
    id: r['id'] as String,
    householdId: r['household_id'] as String,
    name: r['name'] as String,
    icon: r['icon'] as String?,
    sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
  );

  static DateTime? _date(Object? v) =>
      v == null ? null : DateTime.parse(v as String);

  static CleaningTask _task(Map<String, dynamic> r) => CleaningTask(
    id: r['id'] as String,
    householdId: r['household_id'] as String,
    roomId: r['room_id'] as String,
    name: r['name'] as String,
    frequencyDays: (r['frequency_days'] as num).toInt(),
    effort: (r['effort'] as num?)?.toInt() ?? 2,
    assigneeId: r['assignee_id'] as String?,
    rotateAssignee: r['rotate_assignee'] as bool? ?? false,
    lastCompletedAt: _date(r['last_completed_at']),
    createdAt: _date(r['created_at'])!,
  );

  static TaskCompletion _completion(Map<String, dynamic> r) => TaskCompletion(
    id: r['id'] as String,
    taskId: r['task_id'] as String,
    completedBy: r['completed_by'] as String?,
    completedAt: _date(r['completed_at'])!,
  );

  @override
  Future<List<Room>> fetchRooms(String householdId) => _guard(() async {
    final rows = await _client
        .from('rooms')
        .select('id, household_id, name, icon, sort_order')
        .eq('household_id', householdId)
        .order('sort_order', ascending: true)
        .order('created_at', ascending: true);
    return rows.map(_room).toList();
  });

  @override
  Future<Room> createRoom(
    String householdId, {
    required String name,
    String? icon,
  }) => _guard(() async {
    final row = await _client
        .from('rooms')
        .insert({
          'household_id': householdId,
          'name': name.trim(),
          'icon': icon,
        })
        .select('id, household_id, name, icon, sort_order')
        .single();
    return _room(row);
  });

  @override
  Future<Room> updateRoom(Room room) => _guard(() async {
    final row = await _client
        .from('rooms')
        .update({'name': room.name.trim(), 'icon': room.icon})
        .eq('id', room.id)
        .select('id, household_id, name, icon, sort_order')
        .single();
    return _room(row);
  });

  @override
  Future<void> deleteRoom(String roomId) => _guard(() async {
    final rows = await _client
        .from('rooms')
        .delete()
        .eq('id', roomId)
        .select('id');
    if (rows.isEmpty) throw CleaningFailure.forbidden;
  });

  @override
  Future<List<CleaningTask>> fetchTasks(String householdId) => _guard(() async {
    final rows = await _client
        .from('cleaning_tasks')
        .select(_taskColumns)
        .eq('household_id', householdId)
        .order('created_at', ascending: true);
    return rows.map(_task).toList();
  });

  Map<String, Object?> _taskFields(CleaningTask t) => {
    'room_id': t.roomId,
    'name': t.name.trim(),
    'frequency_days': t.frequencyDays,
    'effort': t.effort,
    'assignee_id': t.assigneeId,
    'rotate_assignee': t.rotateAssignee,
  };

  @override
  Future<CleaningTask> createTask(CleaningTask draft) => _guard(() async {
    final row = await _client
        .from('cleaning_tasks')
        .insert({'household_id': draft.householdId, ..._taskFields(draft)})
        .select(_taskColumns)
        .single();
    return _task(row);
  });

  @override
  Future<CleaningTask> updateTask(CleaningTask task) => _guard(() async {
    final row = await _client
        .from('cleaning_tasks')
        .update(_taskFields(task))
        .eq('id', task.id)
        .select(_taskColumns)
        .single();
    return _task(row);
  });

  @override
  Future<void> deleteTask(String taskId) => _guard(() async {
    final rows = await _client
        .from('cleaning_tasks')
        .delete()
        .eq('id', taskId)
        .select('id');
    if (rows.isEmpty) throw CleaningFailure.forbidden;
  });

  @override
  Future<TaskCompletion> completeTask(
    CleaningTask task, {
    required String completionId,
  }) => _guard(() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw CleaningFailure.forbidden;
    try {
      final row = await _client
          .from('task_completions')
          .insert({
            'id': completionId,
            'household_id': task.householdId,
            'task_id': task.id,
            'completed_by': uid,
          })
          .select('id, task_id, completed_by, completed_at')
          .single();
      return _completion(row);
    } on PostgrestException catch (e) {
      // 23505: ya se registró (reintento) → devolver el existente.
      if (e.code != '23505') rethrow;
      final row = await _client
          .from('task_completions')
          .select('id, task_id, completed_by, completed_at')
          .eq('id', completionId)
          .single();
      return _completion(row);
    }
  });

  @override
  Future<void> undoCompletion(String completionId) => _guard(() async {
    final rows = await _client
        .from('task_completions')
        .delete()
        .eq('id', completionId)
        .select('id');
    if (rows.isEmpty) throw CleaningFailure.forbidden;
  });

  @override
  Future<List<TaskCompletion>> fetchHistory(
    String householdId, {
    int limit = 50,
  }) => _guard(() async {
    final rows = await _client
        .from('task_completions')
        .select('id, task_id, completed_by, completed_at')
        .eq('household_id', householdId)
        .order('completed_at', ascending: false)
        .limit(limit);
    return rows.map(_completion).toList();
  });
}
