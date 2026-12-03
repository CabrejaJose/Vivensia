/// Habitación del hogar.
class Room {
  const Room({
    required this.id,
    required this.householdId,
    required this.name,
    this.icon,
    this.sortOrder = 0,
  });

  final String id;
  final String householdId;
  final String name;

  /// Clave de icono (ver `RoomIcons`).
  final String? icon;
  final int sortOrder;

  Room copyWith({String? name, String? icon}) => Room(
    id: id,
    householdId: householdId,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    sortOrder: sortOrder,
  );
}

/// Tarea recurrente de limpieza.
class CleaningTask {
  const CleaningTask({
    required this.id,
    required this.householdId,
    required this.roomId,
    required this.name,
    required this.frequencyDays,
    required this.createdAt,
    this.effort = 2,
    this.assigneeId,
    this.rotateAssignee = false,
    this.lastCompletedAt,
  });

  final String id;
  final String householdId;
  final String roomId;
  final String name;

  /// Cada cuántos días toca (1–365).
  final int frequencyDays;

  /// Esfuerzo 1 (ligero) – 3 (pesado). Se usa para puntos y carga doméstica.
  final int effort;
  final String? assigneeId;
  final bool rotateAssignee;
  final DateTime? lastCompletedAt;
  final DateTime createdAt;

  CleaningTask copyWith({
    String? roomId,
    String? name,
    int? frequencyDays,
    int? effort,
    String? assigneeId,
    bool clearAssignee = false,
    bool? rotateAssignee,
    DateTime? lastCompletedAt,
    bool clearLastCompleted = false,
  }) => CleaningTask(
    id: id,
    householdId: householdId,
    roomId: roomId ?? this.roomId,
    name: name ?? this.name,
    frequencyDays: frequencyDays ?? this.frequencyDays,
    effort: effort ?? this.effort,
    assigneeId: clearAssignee ? null : (assigneeId ?? this.assigneeId),
    rotateAssignee: rotateAssignee ?? this.rotateAssignee,
    lastCompletedAt: clearLastCompleted
        ? null
        : (lastCompletedAt ?? this.lastCompletedAt),
    createdAt: createdAt,
  );
}

/// Registro de una tarea completada.
class TaskCompletion {
  const TaskCompletion({
    required this.id,
    required this.taskId,
    required this.completedAt,
    this.completedBy,
  });

  final String id;
  final String taskId;
  final String? completedBy;
  final DateTime completedAt;
}
