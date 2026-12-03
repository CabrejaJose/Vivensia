import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/gamification.dart';
import '../../domain/repositories/gamification_repository.dart';

/// Gamificación y carga doméstica en Supabase. RLS limita al hogar.
class SupabaseGamificationRepository implements GamificationRepository {
  SupabaseGamificationRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on GamificationFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' || 'PGRST116' => GamificationFailure.forbidden,
        '23514' ||
        '23503' ||
        '23505' ||
        '22P02' ||
        '22008' => GamificationFailure.invalidInput,
        _ => GamificationFailure.unexpected,
      };
    } on SocketException {
      throw GamificationFailure.network;
    } on TimeoutException {
      throw GamificationFailure.network;
    } catch (_) {
      throw GamificationFailure.unexpected;
    }
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<HouseholdCompanion> fetchCompanion(String householdId) =>
      _guard(() async {
        final row = await _client
            .from('household_companions')
            .select()
            .eq('household_id', householdId)
            .maybeSingle();
        if (row == null) return HouseholdCompanion(householdId: householdId);
        return HouseholdCompanion(
          householdId: row['household_id'] as String,
          name: row['name'] as String,
          weeklyGoal: row['weekly_goal'] as int,
        );
      });

  @override
  Future<void> saveCompanion(HouseholdCompanion c) => _guard(() async {
    await _client.from('household_companions').upsert({
      'household_id': c.householdId,
      'name': c.name.trim(),
      'weekly_goal': c.weeklyGoal,
    });
  });

  @override
  Future<List<ActivityPoint>> fetchPoints(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('household_activity_points')
            .select()
            .eq('household_id', householdId)
            .order('earned_on', ascending: false);
        return [
          for (final r in rows)
            ActivityPoint(
              id: r['id'] as String,
              householdId: r['household_id'] as String,
              userId: r['user_id'] as String,
              source:
                  ActivitySource.values.asNameMap()[r['source']] ??
                  ActivitySource.manual,
              points: r['points'] as int,
              earnedOn: DateTime.parse(r['earned_on'] as String),
              note: r['note'] as String?,
            ),
        ];
      });

  @override
  Future<void> addPoint(ActivityPoint entry) => _guard(() async {
    await _client.from('household_activity_points').insert({
      'id': entry.id,
      'household_id': entry.householdId,
      'user_id': entry.userId,
      'source': entry.source.name,
      'points': entry.points,
      'note': entry.note,
      'earned_on': _date(entry.earnedOn),
    });
  });

  @override
  Future<void> deletePoint(String pointId) => _guard(() async {
    await _client
        .from('household_activity_points')
        .delete()
        .eq('id', pointId);
  });
}
