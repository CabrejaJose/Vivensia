enum ActivitySource { cleaning, shopping, maintenance, cooking, manual }

/// Registro de puntos por actividad doméstica del hogar.
class ActivityPoint {
  const ActivityPoint({
    required this.id,
    required this.householdId,
    required this.userId,
    required this.points,
    required this.earnedOn,
    this.source = ActivitySource.manual,
    this.note,
  });

  final String id;
  final String householdId;
  final String userId;
  final int points;
  final DateTime earnedOn;
  final ActivitySource source;
  final String? note;
}

/// Planta/compañero colaborativo del hogar (crece con la meta semanal).
class HouseholdCompanion {
  const HouseholdCompanion({
    required this.householdId,
    this.name = 'Brote',
    this.weeklyGoal = 100,
  });

  final String householdId;
  final String name;
  final int weeklyGoal;
}

enum CompanionStage { seed, sprout, bloom, flourish }

enum AchievementId {
  firstStep,
  weekStreak,
  teamEffort,
  centuryPoints,
  balancedHome,
}

/// Participación de un integrante en la carga doméstica.
class MemberLoad {
  const MemberLoad({
    required this.userId,
    required this.points,
    required this.share,
  });

  final String userId;
  final int points;

  /// Proporción entre 0.0 y 1.0 del total del hogar.
  final double share;
}
