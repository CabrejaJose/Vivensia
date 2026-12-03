import '../entities/maintenance.dart';

enum MaintenanceFailure implements Exception {
  network,
  forbidden,
  invalidInput,
  unexpected,
}

/// Equipos, revisiones e historial del hogar. Lanzan [MaintenanceFailure].
abstract interface class MaintenanceRepository {
  Future<List<HomeAsset>> fetchAssets(String householdId);
  Future<void> saveAsset(HomeAsset asset, {required bool isNew});

  /// Borra el equipo con sus revisiones e historial.
  Future<void> deleteAsset(String assetId);

  Future<List<MaintenanceTask>> fetchTasks(String householdId);
  Future<void> saveTask(MaintenanceTask task, {required bool isNew});
  Future<void> deleteTask(String taskId);

  /// Historial de una revisión, del más reciente al más antiguo.
  Future<List<MaintenanceLog>> fetchLogs(String householdId, String taskId);

  /// Registra que se hizo (actualiza la última revisión).
  Future<void> logDone(String householdId, MaintenanceLog log);

  /// Deshace un registro (recalcula la última revisión).
  Future<void> deleteLog(String logId);
}
