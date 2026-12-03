import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/integrations/automation_bridge.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/ids.dart';
import '../../households/application/household_providers.dart';
import '../data/repositories/in_memory_cleaning_repository.dart';
import '../domain/cleaning_status.dart';
import '../domain/entities/cleaning.dart';
import '../domain/repositories/cleaning_repository.dart';

/// Por defecto, datos de demostración en memoria. Con backend se sobrescribe
/// en `bootstrap()` con Supabase.
final cleaningRepositoryProvider = Provider<CleaningRepository>(
  (ref) => InMemoryCleaningRepository.demo(clock: ref.read(clockProvider)),
);

/// Datos de limpieza del hogar activo.
class CleaningData {
  const CleaningData({required this.rooms, required this.tasks});

  final List<Room> rooms;
  final List<CleaningTask> tasks;

  Room? roomOf(CleaningTask task) =>
      rooms.where((r) => r.id == task.roomId).firstOrNull;

  List<CleaningTask> tasksIn(String roomId) =>
      tasks.where((t) => t.roomId == roomId).toList();
}

final cleaningDataProvider = FutureProvider<CleaningData?>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return null;
  final repo = ref.watch(cleaningRepositoryProvider);
  final results = await Future.wait([
    repo.fetchRooms(household.id),
    repo.fetchTasks(household.id),
  ]);
  return CleaningData(
    rooms: results[0] as List<Room>,
    tasks: results[1] as List<CleaningTask>,
  );
}, retry: (retryCount, error) => null);

final cleaningHistoryProvider = FutureProvider<List<TaskCompletion>>((
  ref,
) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(cleaningRepositoryProvider).fetchHistory(household.id);
}, retry: (retryCount, error) => null);

/// Número de tareas que tocan hoy o están atrasadas (para Inicio).
final cleaningDueCountProvider = Provider<int?>((ref) {
  final data = ref.watch(cleaningDataProvider).value;
  if (data == null) return null;
  final now = ref.watch(clockProvider)();
  return data.tasks.where((t) => cleaningStateOf(t, now).needsAttention).length;
});

/// Casos de uso de limpieza. Lanzan [CleaningFailure].
class CleaningActions {
  CleaningActions(this._ref);

  final Ref _ref;

  CleaningRepository get _repo => _ref.read(cleaningRepositoryProvider);

  String get _householdId {
    final h = _ref.read(activeHouseholdProvider);
    if (h == null) throw CleaningFailure.forbidden;
    return h.id;
  }

  void _refresh() {
    _ref
      ..invalidate(cleaningDataProvider)
      ..invalidate(cleaningHistoryProvider);
  }

  Future<Room> addRoom(String name, {String? icon}) async {
    final room = await _repo.createRoom(_householdId, name: name, icon: icon);
    _refresh();
    return room;
  }

  Future<void> updateRoom(Room room) async {
    await _repo.updateRoom(room);
    _refresh();
  }

  Future<void> deleteRoom(String roomId) async {
    await _repo.deleteRoom(roomId);
    _refresh();
  }

  Future<void> saveTask({
    String? id,
    required String roomId,
    required String name,
    required int frequencyDays,
    int effort = 2,
    String? assigneeId,
    bool rotateAssignee = false,
  }) async {
    final draft = CleaningTask(
      id: id ?? '',
      householdId: _householdId,
      roomId: roomId,
      name: name.trim(),
      frequencyDays: frequencyDays,
      effort: effort,
      assigneeId: assigneeId,
      rotateAssignee: rotateAssignee,
      createdAt: _ref.read(clockProvider)(),
    );
    if (id == null) {
      await _repo.createTask(draft);
    } else {
      final current = _ref
          .read(cleaningDataProvider)
          .value
          ?.tasks
          .where((t) => t.id == id)
          .firstOrNull;
      await _repo.updateTask(
        current == null
            ? draft
            : current.copyWith(
                roomId: roomId,
                name: name.trim(),
                frequencyDays: frequencyDays,
                effort: effort,
                assigneeId: assigneeId,
                clearAssignee: assigneeId == null,
                rotateAssignee: rotateAssignee,
              ),
      );
    }
    _refresh();
  }

  Future<void> deleteTask(String taskId) async {
    await _repo.deleteTask(taskId);
    _refresh();
  }

  /// Devuelve el id del completado (para poder deshacerlo).
  Future<String> complete(CleaningTask task) async {
    final completion = await _repo.completeTask(task, completionId: newUuid());
    await _ref
        .read(automationDispatcherProvider)
        .onCleaningCompleted(
          completionId: completion.id,
          taskName: task.name,
          effort: task.effort,
        );
    _refresh();
    return completion.id;
  }

  Future<void> undo(String completionId) async {
    await _repo.undoCompletion(completionId);
    await _ref
        .read(automationDispatcherProvider)
        .onCleaningUndone(completionId: completionId);
    _refresh();
  }
}

final cleaningActionsProvider = Provider<CleaningActions>(CleaningActions.new);
