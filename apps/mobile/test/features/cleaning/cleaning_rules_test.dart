import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/core/utils/ids.dart';
import 'package:vivensia/features/cleaning/data/repositories/in_memory_cleaning_repository.dart';
import 'package:vivensia/features/cleaning/domain/cleaning_status.dart';
import 'package:vivensia/features/cleaning/domain/entities/cleaning.dart';
import 'package:vivensia/features/cleaning/domain/repositories/cleaning_repository.dart';

final _now = DateTime(2026, 12, 3, 12);

CleaningTask _task({
  int every = 7,
  int? doneDaysAgo,
  int createdDaysAgo = 30,
}) => CleaningTask(
  id: 't',
  householdId: 'h',
  roomId: 'r',
  name: 'Aspirar',
  frequencyDays: every,
  lastCompletedAt: doneDaysAgo == null
      ? null
      : _now.subtract(Duration(days: doneDaysAgo)),
  createdAt: _now.subtract(Duration(days: createdDaysAgo)),
);

void main() {
  group('Indicador de necesidad de limpieza', () {
    test('niveles según el tiempo transcurrido', () {
      expect(
        cleaningStateOf(_task(doneDaysAgo: 1), _now).level,
        CleaningLevel.fresh,
      );
      expect(
        cleaningStateOf(_task(doneDaysAgo: 5), _now).level,
        CleaningLevel.soon,
      );
      expect(
        cleaningStateOf(_task(doneDaysAgo: 8), _now).level,
        CleaningLevel.due,
      );
      expect(
        cleaningStateOf(_task(doneDaysAgo: 12), _now).level,
        CleaningLevel.overdue,
      );
    });

    test('una tarea nunca hecha cuenta desde su creación', () {
      final s = cleaningStateOf(_task(createdDaysAgo: 2), _now);
      expect(s.level, CleaningLevel.fresh);
      expect(
        s.dueAt,
        _now.subtract(const Duration(days: 2)).add(const Duration(days: 7)),
      );
    });

    test('limpieza media y orden por urgencia', () {
      final fresh = _task(doneDaysAgo: 0);
      final late = CleaningTask(
        id: 'late',
        householdId: 'h',
        roomId: 'r',
        name: 'Baño',
        frequencyDays: 7,
        lastCompletedAt: _now.subtract(const Duration(days: 14)),
        createdAt: _now,
      );
      expect(cleanlinessOf([], _now), 1);
      expect(cleanlinessOf([fresh, late], _now), closeTo(0.5, 0.01));
      expect(byUrgency([fresh, late], _now).first.id, 'late');
    });
  });

  group('Reglas (repositorio en memoria = servidor)', () {
    late InMemoryCleaningRepository repo;
    late Room room;

    setUp(() async {
      repo = InMemoryCleaningRepository(
        userId: 'ana',
        memberOrder: const {
          'h': ['ana', 'luis', 'sofia'],
        },
        clock: () => _now,
      );
      room = await repo.createRoom('h', name: 'Cocina', icon: 'kitchen');
    });

    Future<CleaningTask> create({bool rotate = false, String? assignee}) =>
        repo.createTask(
          CleaningTask(
            id: '',
            householdId: 'h',
            roomId: room.id,
            name: 'Fregar',
            frequencyDays: 1,
            assigneeId: assignee,
            rotateAssignee: rotate,
            createdAt: _now,
          ),
        );

    test('valida nombre, frecuencia y habitación del mismo hogar', () async {
      expect(
        () => repo.createTask(
          CleaningTask(
            id: '',
            householdId: 'otro',
            roomId: room.id,
            name: 'x',
            frequencyDays: 1,
            createdAt: _now,
          ),
        ),
        throwsA(CleaningFailure.invalidInput),
      );
      expect(
        () => repo.createTask(
          CleaningTask(
            id: '',
            householdId: 'h',
            roomId: room.id,
            name: 'x',
            frequencyDays: 0,
            createdAt: _now,
          ),
        ),
        throwsA(CleaningFailure.invalidInput),
      );
    });

    test('completar es idempotente y rota de forma circular', () async {
      var task = await create(rotate: true, assignee: 'sofia');
      final id = newUuid();
      await repo.completeTask(task, completionId: id);
      await repo.completeTask(task, completionId: id);
      expect(
        await repo.fetchHistory('h'),
        hasLength(1),
        reason: 'sin duplicados',
      );
      task = (await repo.fetchTasks('h')).single;
      expect(task.assigneeId, 'ana', reason: 'Sofía → Ana (circular)');
      expect(task.lastCompletedAt, _now);
    });

    test('deshacer recalcula la última limpieza', () async {
      final task = await create();
      final id = newUuid();
      await repo.completeTask(task, completionId: id);
      await repo.undoCompletion(id);
      expect((await repo.fetchTasks('h')).single.lastCompletedAt, isNull);
    });

    test('borrar la habitación borra sus tareas e historial', () async {
      final task = await create();
      await repo.completeTask(task, completionId: newUuid());
      await repo.deleteRoom(room.id);
      expect(await repo.fetchTasks('h'), isEmpty);
      expect(await repo.fetchHistory('h'), isEmpty);
    });
  });

  test('newUuid genera UUID v4 válidos y distintos', () {
    final a = newUuid();
    expect(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(a),
      isTrue,
    );
    expect(newUuid(), isNot(a));
  });
}
