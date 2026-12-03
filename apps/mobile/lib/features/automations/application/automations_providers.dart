import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../households/application/household_providers.dart';
import '../data/repositories/in_memory_automations_repository.dart';
import '../domain/entities/automation.dart';
import '../domain/repositories/automations_repository.dart';

final automationsRepositoryProvider = Provider<AutomationsRepository>(
  (ref) => InMemoryAutomationsRepository.demo(clock: ref.read(clockProvider)),
);

final automationRulesProvider = FutureProvider<List<AutomationRule>>((
  ref,
) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(automationsRepositoryProvider).fetchRules(household.id);
}, retry: (retryCount, error) => null);

final automationRunsProvider = FutureProvider<List<AutomationRun>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(automationsRepositoryProvider).fetchRuns(household.id);
}, retry: (retryCount, error) => null);

/// Casos de uso de automatizaciones. Lanzan [AutomationsFailure].
class AutomationsActions {
  AutomationsActions(this._ref);

  final Ref _ref;

  Future<void> toggleRule(AutomationRuleKey key, bool enabled) async {
    final household = _ref.read(activeHouseholdProvider);
    if (household == null) throw AutomationsFailure.forbidden;
    await _ref
        .read(automationsRepositoryProvider)
        .setRuleEnabled(household.id, key, enabled);
    _ref.invalidate(automationRulesProvider);
  }
}

final automationsActionsProvider = Provider<AutomationsActions>(
  AutomationsActions.new,
);
