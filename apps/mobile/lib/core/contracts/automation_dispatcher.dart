/// Contrato para conectar eventos entre módulos sin acoplarlos entre sí.
/// La implementación vive en `lib/app/integrations/` (ADR 0009).
abstract interface class AutomationDispatcher {
  /// Dispara al completar una tarea de limpieza (puede sumar puntos).
  Future<void> onCleaningCompleted({
    required String completionId,
    required String taskName,
    required int effort,
  });

  /// Dispara al deshacer una limpieza completada (revierte puntos asociados).
  Future<void> onCleaningUndone({required String completionId});

  /// Dispara al registrar una revisión de mantenimiento completada.
  Future<void> onMaintenanceLogged({
    required String logId,
    required String taskTitle,
  });

  /// Dispara al deshacer un registro de mantenimiento.
  Future<void> onMaintenanceLogUndone({required String logId});

  /// Dispara al crear una revisión de mantenimiento (puede crear evento en Agenda).
  Future<void> onMaintenanceTaskCreated({
    required String taskId,
    required String title,
    required DateTime firstDueOn,
  });
}

/// Implementación nula por defecto para pruebas aisladas de un solo feature.
class NoopAutomationDispatcher implements AutomationDispatcher {
  const NoopAutomationDispatcher();

  @override
  Future<void> onCleaningCompleted({
    required String completionId,
    required String taskName,
    required int effort,
  }) async {}

  @override
  Future<void> onCleaningUndone({required String completionId}) async {}

  @override
  Future<void> onMaintenanceLogged({
    required String logId,
    required String taskTitle,
  }) async {}

  @override
  Future<void> onMaintenanceLogUndone({required String logId}) async {}

  @override
  Future<void> onMaintenanceTaskCreated({
    required String taskId,
    required String title,
    required DateTime firstDueOn,
  }) async {}
}
