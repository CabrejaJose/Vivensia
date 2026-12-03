import '../entities/gamification.dart';

enum GamificationFailure implements Exception {
  network,
  forbidden,
  invalidInput,
  unexpected,
}

/// Puntos, carga doméstica y compañero del hogar. Lanzan [GamificationFailure].
abstract interface class GamificationRepository {
  Future<HouseholdCompanion> fetchCompanion(String householdId);
  Future<void> saveCompanion(HouseholdCompanion companion);

  Future<List<ActivityPoint>> fetchPoints(String householdId);
  Future<void> addPoint(ActivityPoint entry);
  Future<void> deletePoint(String pointId);
}
