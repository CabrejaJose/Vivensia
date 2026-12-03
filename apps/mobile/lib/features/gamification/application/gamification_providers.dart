import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/ids.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/domain/auth_status.dart';
import '../../households/application/household_providers.dart';
import '../data/repositories/in_memory_gamification_repository.dart';
import '../domain/entities/gamification.dart';
import '../domain/repositories/gamification_repository.dart';

final gamificationRepositoryProvider = Provider<GamificationRepository>(
  (ref) => InMemoryGamificationRepository.demo(clock: ref.read(clockProvider)),
);

final householdCompanionProvider = FutureProvider<HouseholdCompanion?>((
  ref,
) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return null;
  return ref
      .watch(gamificationRepositoryProvider)
      .fetchCompanion(household.id);
}, retry: (retryCount, error) => null);

final activityPointsProvider = FutureProvider<List<ActivityPoint>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(gamificationRepositoryProvider).fetchPoints(household.id);
}, retry: (retryCount, error) => null);

/// Casos de uso de gamificación y carga doméstica. Lanzan [GamificationFailure].
class GamificationActions {
  GamificationActions(this._ref);

  final Ref _ref;

  GamificationRepository get _repo => _ref.read(gamificationRepositoryProvider);

  String get _householdId {
    final h = _ref.read(activeHouseholdProvider);
    if (h == null) throw GamificationFailure.forbidden;
    return h.id;
  }

  String get _currentUserId {
    final status = _ref.read(authStatusProvider).value;
    return switch (status) {
      AuthSignedIn(:final user) => user.id,
      _ => 'demo-user',
    };
  }

  Future<String> addPoints({
    required ActivitySource source,
    required int points,
    String? note,
  }) async {
    final now = _ref.read(clockProvider)();
    final cleanNote = note?.trim();
    final entry = ActivityPoint(
      id: newUuid(),
      householdId: _householdId,
      userId: _currentUserId,
      source: source,
      points: points,
      earnedOn: DateTime(now.year, now.month, now.day),
      note: (cleanNote == null || cleanNote.isEmpty) ? null : cleanNote,
    );
    await _repo.addPoint(entry);
    _ref.invalidate(activityPointsProvider);
    return entry.id;
  }

  Future<void> deletePoint(String pointId) async {
    await _repo.deletePoint(pointId);
    _ref.invalidate(activityPointsProvider);
  }

  Future<void> updateCompanion({
    required String name,
    required int weeklyGoal,
  }) async {
    await _repo.saveCompanion(
      HouseholdCompanion(
        householdId: _householdId,
        name: name.trim(),
        weeklyGoal: weeklyGoal,
      ),
    );
    _ref.invalidate(householdCompanionProvider);
  }
}

final gamificationActionsProvider = Provider<GamificationActions>(
  GamificationActions.new,
);
