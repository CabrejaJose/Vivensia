import '../../../../core/utils/ids.dart';
import '../../domain/cleaning_status.dart';
import '../../domain/entities/cleaning.dart';
import '../../domain/repositories/cleaning_repository.dart';

/// Limpieza en memoria: modo demostración y pruebas. Replica las reglas del
/// servidor (rotación circular, idempotencia, deshacer recalcula).
class InMemoryCleaningRepository implements CleaningRepository {
  InMemoryCleaningRepository({
    this.userId = 'demo-user',
    this.memberOrder = const {},
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  /// Datos de ejemplo para el hogar de demostración.
  factory InMemoryCleaningRepository.demo({DateTime Function()? clock}) {
    final repo = InMemoryCleaningRepository(
      memberOrder: const {
        'demo-household': ['demo-user', 'demo-luis', 'demo-sofia'],
      },
      clock: clock,
    );
    final now = repo._now();
    const h = 'demo-household';
    Room room(String id, String name, String icon, int order) {
      final r = Room(
        id: id,
        householdId: h,
        name: name,
        icon: icon,
        sortOrder: order,
      );
      repo._rooms[id] = r;
      return r;
    }

    void task(
      String id,
      Room r,
      String name,
      int every,
      int daysAgo, {
      String? assignee,
      bool rotate = false,
      int effort = 2,
    }) {
      repo._tasks[id] = CleaningTask(
        id: id,
        householdId: h,
        roomId: r.id,
        name: name,
        frequencyDays: every,
        effort: effort,
        assigneeId: assignee,
        rotateAssignee: rotate,
        lastCompletedAt: now.subtract(Duration(days: daysAgo)),
        createdAt: now.subtract(const Duration(days: 60)),
      );
    }

    final kitchen = room('demo-kitchen', 'Cocina', 'kitchen', 0);
    final bath = room('demo-bath', 'Baño', 'bathroom', 1);
    final living = room('demo-living', 'Sala', 'living', 2);
    final bedroom = room('demo-bedroom', 'Dormitorio', 'bedroom', 3);
    task(
      't1',
      kitchen,
      'Fregar los platos',
      1,
      1,
      assignee: 'demo-user',
      rotate: true,
      effort: 1,
    );
    task('t2', kitchen, 'Limpiar la encimera', 3, 2, assignee: 'demo-luis');
    task(
      't3',
      bath,
      'Limpiar el inodoro',
      7,
      9,
      assignee: 'demo-sofia',
      effort: 3,
    );
    task('t4', bath, 'Cambiar las toallas', 7, 4);
    task('t5', living, 'Aspirar', 7, 7, assignee: 'demo-user');
    task('t6', bedroom, 'Cambiar las sábanas', 14, 3, assignee: 'demo-luis');
    return repo;
  }

  final String userId;

  /// Orden de integrantes por hogar (para la rotación).
  final Map<String, List<String>> memberOrder;
  final DateTime Function() _now;

  final Map<String, Room> _rooms = {};
  final Map<String, CleaningTask> _tasks = {};
  final Map<String, TaskCompletion> _completions = {};
  int _seq = 0;

  CleaningFailure? nextFailure;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  @override
  Future<List<Room>> fetchRooms(String householdId) async {
    _check();
    return _rooms.values.where((r) => r.householdId == householdId).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  @override
  Future<Room> createRoom(
    String householdId, {
    required String name,
    String? icon,
  }) async {
    _check();
    if (validateCleaningName(name, max: 60) != null) {
      throw CleaningFailure.invalidInput;
    }
    final room = Room(
      id: 'room-${++_seq}',
      householdId: householdId,
      name: name.trim(),
      icon: icon,
      sortOrder: _rooms.length,
    );
    _rooms[room.id] = room;
    return room;
  }

  @override
  Future<Room> updateRoom(Room room) async {
    _check();
    if (validateCleaningName(room.name, max: 60) != null) {
      throw CleaningFailure.invalidInput;
    }
    _rooms[room.id] = room;
    return room;
  }

  @override
  Future<void> deleteRoom(String roomId) async {
    _check();
    _rooms.remove(roomId);
    final taskIds = _tasks.values
        .where((t) => t.roomId == roomId)
        .map((t) => t.id)
        .toSet();
    _tasks.removeWhere((id, _) => taskIds.contains(id));
    _completions.removeWhere((_, c) => taskIds.contains(c.taskId));
  }

  @override
  Future<List<CleaningTask>> fetchTasks(String householdId) async {
    _check();
    return _tasks.values.where((t) => t.householdId == householdId).toList();
  }

  void _validate(CleaningTask t) {
    if (validateCleaningName(t.name) != null ||
        t.frequencyDays < 1 ||
        t.frequencyDays > 365 ||
        _rooms[t.roomId]?.householdId != t.householdId) {
      throw CleaningFailure.invalidInput;
    }
  }

  @override
  Future<CleaningTask> createTask(CleaningTask draft) async {
    _check();
    _validate(draft);
    final task = CleaningTask(
      id: 'task-${++_seq}',
      householdId: draft.householdId,
      roomId: draft.roomId,
      name: draft.name.trim(),
      frequencyDays: draft.frequencyDays,
      effort: draft.effort,
      assigneeId: draft.assigneeId,
      rotateAssignee: draft.rotateAssignee,
      createdAt: _now(),
    );
    _tasks[task.id] = task;
    return task;
  }

  @override
  Future<CleaningTask> updateTask(CleaningTask task) async {
    _check();
    _validate(task);
    _tasks[task.id] = task;
    return task;
  }

  @override
  Future<void> deleteTask(String taskId) async {
    _check();
    _tasks.remove(taskId);
    _completions.removeWhere((_, c) => c.taskId == taskId);
  }

  String? _nextAssignee(CleaningTask task) {
    final order = memberOrder[task.householdId] ?? const <String>[];
    if (order.isEmpty) return task.assigneeId;
    final current = order.indexOf(task.assigneeId ?? userId);
    return order[(current + 1) % order.length];
  }

  @override
  Future<TaskCompletion> completeTask(
    CleaningTask task, {
    required String completionId,
  }) async {
    _check();
    final existing = _completions[completionId];
    if (existing != null) return existing;
    final completion = TaskCompletion(
      id: completionId,
      taskId: task.id,
      completedBy: userId,
      completedAt: _now(),
    );
    _completions[completionId] = completion;
    final current = _tasks[task.id]!;
    _tasks[task.id] = current.copyWith(
      lastCompletedAt: completion.completedAt,
      assigneeId: current.rotateAssignee ? _nextAssignee(current) : null,
    );
    return completion;
  }

  @override
  Future<void> undoCompletion(String completionId) async {
    _check();
    final c = _completions.remove(completionId);
    if (c == null) return;
    final remaining =
        _completions.values.where((x) => x.taskId == c.taskId).toList()
          ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    final task = _tasks[c.taskId];
    if (task != null) {
      _tasks[c.taskId] = remaining.isEmpty
          ? task.copyWith(clearLastCompleted: true)
          : task.copyWith(lastCompletedAt: remaining.first.completedAt);
    }
  }

  @override
  Future<List<TaskCompletion>> fetchHistory(
    String householdId, {
    int limit = 50,
  }) async {
    _check();
    final ids = _tasks.values
        .where((t) => t.householdId == householdId)
        .map((t) => t.id)
        .toSet();
    return (_completions.values.where((c) => ids.contains(c.taskId)).toList()
          ..sort((a, b) => b.completedAt.compareTo(a.completedAt)))
        .take(limit)
        .toList();
  }

  /// Genera un id de completado nuevo (atajo para pruebas).
  String newCompletionId() => newUuid();
}
