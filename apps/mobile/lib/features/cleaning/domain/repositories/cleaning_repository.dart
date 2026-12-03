import '../entities/cleaning.dart';

enum CleaningFailure implements Exception {
  network,
  forbidden,
  invalidInput,
  unexpected,
}

/// Limpieza del hogar. Los métodos lanzan [CleaningFailure].
abstract interface class CleaningRepository {
  Future<List<Room>> fetchRooms(String householdId);

  Future<Room> createRoom(
    String householdId, {
    required String name,
    String? icon,
  });

  Future<Room> updateRoom(Room room);

  Future<void> deleteRoom(String roomId);

  Future<List<CleaningTask>> fetchTasks(String householdId);

  Future<CleaningTask> createTask(CleaningTask draft);

  Future<CleaningTask> updateTask(CleaningTask task);

  Future<void> deleteTask(String taskId);

  /// Registra la tarea como hecha por el usuario actual. [completionId] lo
  /// genera el cliente para que reintentar no duplique el registro.
  Future<TaskCompletion> completeTask(
    CleaningTask task, {
    required String completionId,
  });

  Future<void> undoCompletion(String completionId);

  Future<List<TaskCompletion>> fetchHistory(
    String householdId, {
    int limit = 50,
  });
}
