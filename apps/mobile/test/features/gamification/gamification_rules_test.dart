import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/features/gamification/domain/entities/gamification.dart';
import 'package:vivensia/features/gamification/domain/gamification_rules.dart';

void main() {
  final today = DateTime(2026, 11, 24); // martes

  ActivityPoint pt(String id, String user, int points, DateTime day) =>
      ActivityPoint(
        id: id,
        householdId: 'h1',
        userId: user,
        points: points,
        earnedOn: day,
      );

  group('weeklyPointsOf y companionStageOf', () {
    test('suma solo los puntos de la semana actual (lunes a domingo)', () {
      final entries = [
        pt('1', 'u1', 30, DateTime(2026, 11, 23)), // lunes
        pt('2', 'u2', 40, DateTime(2026, 11, 24)), // martes
        pt('3', 'u1', 50, DateTime(2026, 11, 22)), // domingo anterior
      ];
      expect(weeklyPointsOf(entries, today), 70);
      expect(totalPointsOf(entries), 120);
      expect(companionStageOf(10, 100), CompanionStage.seed);
      expect(companionStageOf(30, 100), CompanionStage.sprout);
      expect(companionStageOf(70, 100), CompanionStage.bloom);
      expect(companionStageOf(100, 100), CompanionStage.flourish);
    });
  });

  group('streakDaysOf, householdLoadOf y logros', () {
    test('calcula racha consecutiva, reparto y logros desbloqueados', () {
      final entries = [
        pt('1', 'u1', 40, DateTime(2026, 11, 24)),
        pt('2', 'u2', 35, DateTime(2026, 11, 23)),
        pt('3', 'u1', 25, DateTime(2026, 11, 22)),
      ];
      expect(streakDaysOf(entries, today), 3);
      final loads = householdLoadOf(entries, ['u1', 'u2', 'u3']);
      expect(loads.map((l) => (l.userId, l.points)).toList(), [
        ('u1', 65),
        ('u2', 35),
        ('u3', 0),
      ]);
      expect(loads.first.share, closeTo(0.65, 0.001));
      final achs = unlockedAchievementsOf(entries, today);
      expect(
        achs,
        containsAll([
          AchievementId.firstStep,
          AchievementId.weekStreak,
          AchievementId.teamEffort,
          AchievementId.centuryPoints,
          AchievementId.balancedHome,
        ]),
      );
    });
  });
}
