import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/integrations/automation_bridge.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/ids.dart';
import '../../households/application/household_providers.dart';
import '../data/repositories/in_memory_maintenance_repository.dart';
import '../domain/entities/maintenance.dart';
import '../domain/maintenance_rules.dart';
import '../domain/repositories/maintenance_repository.dart';

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>(
  (ref) => InMemoryMaintenanceRepository.demo(clock: ref.read(clockProvider)),
);

DateTime _today(Ref ref) {
  final n = ref.read(clockProvider)();
  return DateTime(n.year, n.month, n.day);
}

final homeAssetsProvider = FutureProvider<List<HomeAsset>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(maintenanceRepositoryProvider).fetchAssets(household.id);
}, retry: (retryCount, error) => null);

final maintenanceTasksProvider = FutureProvider<List<MaintenanceTask>>((
  ref,
) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  final tasks = await ref
      .watch(maintenanceRepositoryProvider)
      .fetchTasks(household.id);
  return sortByDue(tasks);
}, retry: (retryCount, error) => null);

final maintenanceLogsProvider =
    FutureProvider.family<List<MaintenanceLog>, String>((ref, taskId) async {
      final household = ref.watch(activeHouseholdProvider);
      if (household == null) return const [];
      return ref
          .watch(maintenanceRepositoryProvider)
          .fetchLogs(household.id, taskId);
    }, retry: (retryCount, error) => null);

/// Revisiones vencidas o próximas (en los próximos 14 días).
final maintenanceAttentionCountProvider = Provider<int?>((ref) {
  final tasks = ref.watch(maintenanceTasksProvider).value;
  if (tasks == null) return null;
  return attentionCount(tasks, _today(ref));
});

/// Casos de uso de mantenimiento. Lanzan [MaintenanceFailure].
class MaintenanceActions {
  MaintenanceActions(this._ref);

  final Ref _ref;

  MaintenanceRepository get _repo => _ref.read(maintenanceRepositoryProvider);

  String get _householdId {
    final h = _ref.read(activeHouseholdProvider);
    if (h == null) throw MaintenanceFailure.forbidden;
    return h.id;
  }

  String? _clean(String? s) {
    final t = s?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  Future<String> saveAsset({
    String? id,
    required String name,
    required AssetCategory category,
    String? brand,
    String? model,
    DateTime? purchasedOn,
    DateTime? warrantyUntil,
    String? notes,
  }) async {
    final asset = HomeAsset(
      id: id ?? newUuid(),
      householdId: _householdId,
      name: name.trim(),
      category: category,
      brand: _clean(brand),
      model: _clean(model),
      purchasedOn: purchasedOn,
      warrantyUntil: warrantyUntil,
      notes: _clean(notes),
    );
    await _repo.saveAsset(asset, isNew: id == null);
    _ref.invalidate(homeAssetsProvider);
    return asset.id;
  }

  Future<void> deleteAsset(String assetId) async {
    await _repo.deleteAsset(assetId);
    _ref
      ..invalidate(homeAssetsProvider)
      ..invalidate(maintenanceTasksProvider);
  }

  Future<String> saveTask({
    String? id,
    String? assetId,
    required String title,
    int? intervalMonths,
    required DateTime firstDueOn,
    String? notes,
  }) async {
    final task = MaintenanceTask(
      id: id ?? newUuid(),
      householdId: _householdId,
      assetId: assetId,
      title: title.trim(),
      intervalMonths: intervalMonths,
      firstDueOn: DateTime(firstDueOn.year, firstDueOn.month, firstDueOn.day),
      notes: _clean(notes),
    );
    await _repo.saveTask(task, isNew: id == null);
    if (id == null) {
      await _ref
          .read(automationDispatcherProvider)
          .onMaintenanceTaskCreated(
            taskId: task.id,
            title: task.title,
            firstDueOn: task.firstDueOn,
          );
    }
    _ref.invalidate(maintenanceTasksProvider);
    return task.id;
  }

  Future<void> deleteTask(String taskId) async {
    await _repo.deleteTask(taskId);
    _ref
      ..invalidate(maintenanceTasksProvider)
      ..invalidate(maintenanceLogsProvider(taskId));
  }

  /// Registra una revisión completada y devuelve el id del registro (para deshacer).
  Future<String> logDone({
    required String taskId,
    required DateTime doneOn,
    int? costCents,
    String? note,
  }) async {
    final log = MaintenanceLog(
      id: newUuid(),
      taskId: taskId,
      doneOn: DateTime(doneOn.year, doneOn.month, doneOn.day),
      costCents: costCents,
      note: _clean(note),
    );
    await _repo.logDone(_householdId, log);
    final taskTitle = _ref
        .read(maintenanceTasksProvider)
        .value
        ?.where((t) => t.id == taskId)
        .firstOrNull
        ?.title;
    await _ref
        .read(automationDispatcherProvider)
        .onMaintenanceLogged(
          logId: log.id,
          taskTitle: taskTitle ?? '',
        );
    _ref
      ..invalidate(maintenanceTasksProvider)
      ..invalidate(maintenanceLogsProvider(taskId));
    return log.id;
  }

  Future<void> deleteLog({
    required String taskId,
    required String logId,
  }) async {
    await _repo.deleteLog(logId);
    await _ref
        .read(automationDispatcherProvider)
        .onMaintenanceLogUndone(logId: logId);
    _ref
      ..invalidate(maintenanceTasksProvider)
      ..invalidate(maintenanceLogsProvider(taskId));
  }
}

final maintenanceActionsProvider = Provider<MaintenanceActions>(
  MaintenanceActions.new,
);
