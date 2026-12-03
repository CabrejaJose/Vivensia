import '../../domain/entities/gamification.dart';
import '../../domain/repositories/gamification_repository.dart';

/// Gamificación en memoria: modo demostración y pruebas.
class InMemoryGamificationRepository implements GamificationRepository {
  InMemoryGamificationRepository();

  factory InMemoryGamificationRepository.demo({DateTime Function()? clock}) {
    final repo = InMemoryGamificationRepository();
    final now = (clock ?? DateTime.now)();
    final today = DateTime(now.year, now.month, now.day);
    DateTime day(int d) => DateTime(today.year, today.month, today.day + d);
    const h = 'demo-household';

    repo._companions[h] = const HouseholdCompanion(
      householdId: h,
      name: 'Brote',
      weeklyGoal: 100,
    );

    void add(
      String id,
      String userId,
      ActivitySource source,
      int pts,
      int dayOffset, {
      String? note,
    }) {
      repo._points[id] = ActivityPoint(
        id: id,
        householdId: h,
        userId: userId,
        source: source,
        points: pts,
        earnedOn: day(dayOffset),
        note: note,
      );
    }

    add('demo-g-1', 'demo-user', ActivitySource.cleaning, 25, 0, note: 'Cocina');
    add('demo-g-2', 'demo-luis', ActivitySource.shopping, 20, 0, note: 'Supermercado');
    add('demo-g-3', 'demo-sofia', ActivitySource.cooking, 20, -1, note: 'Cena');
    add('demo-g-4', 'demo-user', ActivitySource.maintenance, 15, -1, note: 'Filtros');
    add('demo-g-5', 'demo-luis', ActivitySource.cleaning, 20, -2, note: 'Baño');
    return repo;
  }

  final Map<String, HouseholdCompanion> _companions = {};
  final Map<String, ActivityPoint> _points = {};

  GamificationFailure? nextFailure;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  @override
  Future<HouseholdCompanion> fetchCompanion(String householdId) async {
    _check();
    return _companions[householdId] ??
        HouseholdCompanion(householdId: householdId);
  }

  @override
  Future<void> saveCompanion(HouseholdCompanion c) async {
    _check();
    final name = c.name.trim();
    if (name.isEmpty ||
        name.length > 40 ||
        c.weeklyGoal < 20 ||
        c.weeklyGoal > 5000) {
      throw GamificationFailure.invalidInput;
    }
    _companions[c.householdId] = HouseholdCompanion(
      householdId: c.householdId,
      name: name,
      weeklyGoal: c.weeklyGoal,
    );
  }

  @override
  Future<List<ActivityPoint>> fetchPoints(String householdId) async {
    _check();
    return _points.values.where((p) => p.householdId == householdId).toList()
      ..sort((a, b) => b.earnedOn.compareTo(a.earnedOn));
  }

  @override
  Future<void> addPoint(ActivityPoint entry) async {
    _check();
    if (entry.points < 1 || entry.points > 500 || _points.containsKey(entry.id)) {
      throw GamificationFailure.invalidInput;
    }
    _points[entry.id] = entry;
  }

  @override
  Future<void> deletePoint(String pointId) async {
    _check();
    _points.remove(pointId);
  }
}
