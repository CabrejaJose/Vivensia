import 'entities/gamification.dart';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Lunes de la semana de [today].
DateTime weekStartOf(DateTime today) {
  final d = _day(today);
  return DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
}

/// Puntos acumulados en la semana actual (lunes a domingo).
int weeklyPointsOf(Iterable<ActivityPoint> entries, DateTime today) {
  final start = weekStartOf(today);
  final end = DateTime(start.year, start.month, start.day + 7);
  var sum = 0;
  for (final e in entries) {
    final d = _day(e.earnedOn);
    if (!d.isBefore(start) && d.isBefore(end)) sum += e.points;
  }
  return sum;
}

int totalPointsOf(Iterable<ActivityPoint> entries) =>
    entries.fold(0, (s, e) => s + e.points);

/// Etapa del compañero del hogar según el progreso hacia la meta semanal.
CompanionStage companionStageOf(int weeklyPoints, int weeklyGoal) {
  if (weeklyGoal <= 0) return CompanionStage.seed;
  final ratio = weeklyPoints / weeklyGoal;
  if (ratio >= 1.0) return CompanionStage.flourish;
  if (ratio >= 0.6) return CompanionStage.bloom;
  if (ratio >= 0.25) return CompanionStage.sprout;
  return CompanionStage.seed;
}

/// Progreso acotado entre 0 y 1 para la barra del compañero.
double companionProgressOf(int weeklyPoints, int weeklyGoal) {
  if (weeklyGoal <= 0) return 0;
  final r = weeklyPoints / weeklyGoal;
  return r < 0 ? 0 : (r > 1 ? 1 : r);
}

/// Días consecutivos con al menos una actividad (terminando hoy o ayer).
int streakDaysOf(Iterable<ActivityPoint> entries, DateTime today) {
  final days = {for (final e in entries) _day(e.earnedOn)};
  if (days.isEmpty) return 0;
  var cursor = _day(today);
  if (!days.contains(cursor)) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    if (!days.contains(cursor)) return 0;
  }
  var streak = 0;
  while (days.contains(cursor)) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}

/// Reparto de carga doméstica entre los integrantes (ordenado de mayor a menor).
List<MemberLoad> householdLoadOf(
  Iterable<ActivityPoint> entries,
  Iterable<String> memberIds,
) {
  final totals = <String, int>{for (final id in memberIds) id: 0};
  for (final e in entries) {
    totals[e.userId] = (totals[e.userId] ?? 0) + e.points;
  }
  final grandTotal = totals.values.fold(0, (a, b) => a + b);
  final result = [
    for (final entry in totals.entries)
      MemberLoad(
        userId: entry.key,
        points: entry.value,
        share: grandTotal == 0 ? 0.0 : entry.value / grandTotal,
      ),
  ];
  result.sort((a, b) {
    final c = b.points.compareTo(a.points);
    return c != 0 ? c : a.userId.compareTo(b.userId);
  });
  return result;
}

/// Logros desbloqueados por el hogar.
Set<AchievementId> unlockedAchievementsOf(
  Iterable<ActivityPoint> entries,
  DateTime today,
) {
  final unlocked = <AchievementId>{};
  if (entries.isNotEmpty) unlocked.add(AchievementId.firstStep);
  if (streakDaysOf(entries, today) >= 3) unlocked.add(AchievementId.weekStreak);
  final contributors = {for (final e in entries) e.userId};
  if (contributors.length >= 2) unlocked.add(AchievementId.teamEffort);
  if (totalPointsOf(entries) >= 100) unlocked.add(AchievementId.centuryPoints);
  if (contributors.length >= 2) {
    final loads = householdLoadOf(entries, contributors);
    final maxShare = loads.first.share;
    if (maxShare <= 0.65) unlocked.add(AchievementId.balancedHome);
  }
  return unlocked;
}
