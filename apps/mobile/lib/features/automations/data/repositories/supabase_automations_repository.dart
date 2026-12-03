import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/automations_rules.dart';
import '../../domain/entities/automation.dart';
import '../../domain/repositories/automations_repository.dart';

/// Automatizaciones en Supabase. RLS limita todo al hogar del usuario.
class SupabaseAutomationsRepository implements AutomationsRepository {
  SupabaseAutomationsRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AutomationsFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' || 'PGRST116' => AutomationsFailure.forbidden,
        '23514' ||
        '23503' ||
        '23505' ||
        '22P02' ||
        '22008' => AutomationsFailure.invalidInput,
        _ => AutomationsFailure.unexpected,
      };
    } on SocketException {
      throw AutomationsFailure.network;
    } on TimeoutException {
      throw AutomationsFailure.network;
    } catch (_) {
      throw AutomationsFailure.unexpected;
    }
  }

  @override
  Future<List<AutomationRule>> fetchRules(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('household_automation_rules')
            .select('rule_key, enabled')
            .eq('household_id', householdId);
        final stored = <AutomationRule>[];
        for (final r in rows) {
          final key = AutomationRuleKey.fromDbKey(r['rule_key'] as String?);
          if (key != null) {
            stored.add(
              AutomationRule(key: key, enabled: r['enabled'] as bool? ?? true),
            );
          }
        }
        return mergeAutomationRules(stored);
      });

  @override
  Future<void> setRuleEnabled(
    String householdId,
    AutomationRuleKey key,
    bool enabled,
  ) => _guard(() async {
    await _client.from('household_automation_rules').upsert({
      'household_id': householdId,
      'rule_key': key.dbKey,
      'enabled': enabled,
    });
  });

  @override
  Future<List<AutomationRun>> fetchRuns(String householdId) => _guard(() async {
    final rows = await _client
        .from('automation_runs')
        .select()
        .eq('household_id', householdId)
        .order('created_at', ascending: false)
        .limit(30);
    final list = <AutomationRun>[];
    for (final r in rows) {
      final key = AutomationRuleKey.fromDbKey(r['rule_key'] as String?);
      if (key == null) continue;
      list.add(
        AutomationRun(
          id: r['id'] as String,
          householdId: r['household_id'] as String,
          ruleKey: key,
          summary: r['summary'] as String,
          createdAt: DateTime.parse(r['created_at'] as String),
          sourceRefId: r['source_ref_id'] as String?,
          targetRefId: r['target_ref_id'] as String?,
        ),
      );
    }
    return list;
  });

  @override
  Future<void> recordRun(AutomationRun run) => _guard(() async {
    await _client.from('automation_runs').insert({
      'id': run.id,
      'household_id': run.householdId,
      'rule_key': run.ruleKey.dbKey,
      'summary': run.summary.trim(),
      'source_ref_id': run.sourceRefId,
      'target_ref_id': run.targetRefId,
    });
  });

  @override
  Future<void> deleteRun(String runId) => _guard(() async {
    await _client.from('automation_runs').delete().eq('id', runId);
  });
}
