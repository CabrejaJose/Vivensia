import '../../domain/entities/maintenance.dart';
import '../../domain/repositories/maintenance_repository.dart';

/// Mantenimiento en memoria: modo demostración y pruebas.
class InMemoryMaintenanceRepository implements MaintenanceRepository {
  InMemoryMaintenanceRepository();

  /// Equipos y revisiones de ejemplo alrededor de "hoy".
  factory InMemoryMaintenanceRepository.demo({DateTime Function()? clock}) {
    final repo = InMemoryMaintenanceRepository();
    final now = (clock ?? DateTime.now)();
    final today = DateTime(now.year, now.month, now.day);
    DateTime day(int d) => DateTime(today.year, today.month, today.day + d);
    const h = 'demo-household';

    void asset(
      String id,
      String name,
      AssetCategory category, {
      String? brand,
      int? boughtDaysAgo,
      int? warrantyIn,
    }) {
      repo._assets[id] = HomeAsset(
        id: id,
        householdId: h,
        name: name,
        category: category,
        brand: brand,
        purchasedOn: boughtDaysAgo == null ? null : day(-boughtDaysAgo),
        warrantyUntil: warrantyIn == null ? null : day(warrantyIn),
      );
    }

    asset(
      'demo-a-washer',
      'Lavadora',
      AssetCategory.appliance,
      brand: 'Marca A',
      boughtDaysAgo: 700,
      warrantyIn: 20,
    );
    asset(
      'demo-a-car',
      'Coche familiar',
      AssetCategory.vehicle,
      boughtDaysAgo: 1500,
    );
    asset(
      'demo-a-ac',
      'Aire acondicionado',
      AssetCategory.home,
      boughtDaysAgo: 400,
      warrantyIn: 330,
    );

    void task(
      String id,
      String title, {
      String? assetId,
      int? every,
      required int firstDueIn,
      int? lastDoneDaysAgo,
    }) {
      repo._tasks[id] = MaintenanceTask(
        id: id,
        householdId: h,
        title: title,
        assetId: assetId,
        intervalMonths: every,
        firstDueOn: day(firstDueIn),
        lastDoneOn: lastDoneDaysAgo == null ? null : day(-lastDoneDaysAgo),
      );
    }

    // Vencida: cambio de aceite cada 6 meses, hecho hace ~7 meses.
    task(
      'demo-t-oil',
      'Cambio de aceite',
      assetId: 'demo-a-car',
      every: 6,
      firstDueIn: -400,
      lastDoneDaysAgo: 200,
    );
    // Próxima: limpiar filtros del aire, en 5 días.
    task(
      'demo-t-ac',
      'Limpiar filtros',
      assetId: 'demo-a-ac',
      every: 3,
      firstDueIn: 5,
    );
    task(
      'demo-t-washer',
      'Limpiar el filtro de la lavadora',
      assetId: 'demo-a-washer',
      every: 2,
      firstDueIn: 40,
    );
    task('demo-t-gutters', 'Limpiar canalones', firstDueIn: 60);

    repo._logs['demo-l-oil'] = MaintenanceLog(
      id: 'demo-l-oil',
      taskId: 'demo-t-oil',
      doneOn: day(-200),
      costCents: 6500,
      note: 'Taller del barrio',
    );
    return repo;
  }

  final Map<String, HomeAsset> _assets = {};
  final Map<String, MaintenanceTask> _tasks = {};
  final Map<String, MaintenanceLog> _logs = {};

  MaintenanceFailure? nextFailure;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  static int _byName(String a, String b) =>
      a.toLowerCase().compareTo(b.toLowerCase());

  @override
  Future<List<HomeAsset>> fetchAssets(String householdId) async {
    _check();
    return _assets.values.where((a) => a.householdId == householdId).toList()
      ..sort((a, b) => _byName(a.name, b.name));
  }

  @override
  Future<void> saveAsset(HomeAsset asset, {required bool isNew}) async {
    _check();
    final name = asset.name.trim();
    final bought = asset.purchasedOn;
    final until = asset.warrantyUntil;
    if (name.isEmpty ||
        name.length > 80 ||
        (bought != null && until != null && until.isBefore(bought))) {
      throw MaintenanceFailure.invalidInput;
    }
    if (isNew == _assets.containsKey(asset.id)) {
      throw isNew
          ? MaintenanceFailure.invalidInput
          : MaintenanceFailure.forbidden;
    }
    _assets[asset.id] = asset;
  }

  @override
  Future<void> deleteAsset(String assetId) async {
    _check();
    _assets.remove(assetId);
    final tasks = _tasks.values.where((t) => t.assetId == assetId).toList();
    for (final t in tasks) {
      _tasks.remove(t.id);
      _logs.removeWhere((_, l) => l.taskId == t.id);
    }
  }

  @override
  Future<List<MaintenanceTask>> fetchTasks(String householdId) async {
    _check();
    return _tasks.values.where((t) => t.householdId == householdId).toList()
      ..sort((a, b) => _byName(a.title, b.title));
  }

  @override
  Future<void> saveTask(MaintenanceTask task, {required bool isNew}) async {
    _check();
    final title = task.title.trim();
    final every = task.intervalMonths;
    if (title.isEmpty ||
        title.length > 120 ||
        (every != null && (every < 1 || every > 120)) ||
        (task.assetId != null && !_assets.containsKey(task.assetId))) {
      throw MaintenanceFailure.invalidInput;
    }
    final existing = _tasks[task.id];
    if (isNew == (existing != null)) {
      throw isNew
          ? MaintenanceFailure.invalidInput
          : MaintenanceFailure.forbidden;
    }
    // La última revisión no se escribe desde el cliente: se conserva.
    _tasks[task.id] = MaintenanceTask(
      id: task.id,
      householdId: task.householdId,
      title: title,
      firstDueOn: task.firstDueOn,
      assetId: task.assetId,
      intervalMonths: every,
      lastDoneOn: existing?.lastDoneOn,
      notes: task.notes,
    );
  }

  @override
  Future<void> deleteTask(String taskId) async {
    _check();
    _tasks.remove(taskId);
    _logs.removeWhere((_, l) => l.taskId == taskId);
  }

  @override
  Future<List<MaintenanceLog>> fetchLogs(
    String householdId,
    String taskId,
  ) async {
    _check();
    return _logs.values.where((l) => l.taskId == taskId).toList()
      ..sort((a, b) => b.doneOn.compareTo(a.doneOn));
  }

  void _syncLastDone(String taskId) {
    final task = _tasks[taskId];
    if (task == null) return;
    DateTime? last;
    for (final l in _logs.values.where((l) => l.taskId == taskId)) {
      if (last == null || l.doneOn.isAfter(last)) last = l.doneOn;
    }
    _tasks[taskId] = MaintenanceTask(
      id: task.id,
      householdId: task.householdId,
      title: task.title,
      firstDueOn: task.firstDueOn,
      assetId: task.assetId,
      intervalMonths: task.intervalMonths,
      lastDoneOn: last,
      notes: task.notes,
    );
  }

  @override
  Future<void> logDone(String householdId, MaintenanceLog log) async {
    _check();
    final task = _tasks[log.taskId];
    if (task == null || task.householdId != householdId) {
      throw MaintenanceFailure.forbidden;
    }
    if ((log.costCents ?? 0) < 0 || _logs.containsKey(log.id)) {
      throw MaintenanceFailure.invalidInput;
    }
    _logs[log.id] = log;
    _syncLastDone(log.taskId);
  }

  @override
  Future<void> deleteLog(String logId) async {
    _check();
    final log = _logs.remove(logId);
    if (log != null) _syncLastDone(log.taskId);
  }
}
