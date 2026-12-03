import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/contracts/automation_dispatcher.dart';
import '../../core/contracts/shopping_list_sink.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/ids.dart';
import '../../features/automations/application/automations_providers.dart';
import '../../features/automations/domain/automations_rules.dart';
import '../../features/automations/domain/entities/automation.dart';
import '../../features/calendar/application/calendar_providers.dart';
import '../../features/calendar/domain/entities/calendar_event.dart';
import '../../features/gamification/application/gamification_providers.dart';
import '../../features/gamification/domain/entities/gamification.dart';
import '../../features/households/application/household_providers.dart';
import '../../features/kitchen/application/kitchen_providers.dart';
import '../../features/kitchen/domain/kitchen_rules.dart';
import 'shopping_bridge.dart';

/// Conecta eventos entre módulos respetando las reglas activas del hogar
/// (ADR 0009). Los features no se importan entre sí.
final automationDispatcherProvider = Provider<AutomationDispatcher>(
  _AutomationBridge.new,
);

/// Acción bajo demanda de "Despensa baja → Compras" usada desde Automatizaciones.
final restockLowAutomationProvider = Provider<Future<String?> Function()>(
  (ref) => () => _AutomationBridge(ref).restockLowPantry(),
);

class _AutomationBridge implements AutomationDispatcher {
  _AutomationBridge(this._ref);

  final Ref _ref;

  Future<bool> _isEnabled(String householdId, AutomationRuleKey key) async {
    final rules = await _ref
        .read(automationsRepositoryProvider)
        .fetchRules(householdId);
    for (final r in rules) {
      if (r.key == key) return r.enabled;
    }
    return true;
  }

  @override
  Future<void> onCleaningCompleted({
    required String completionId,
    required String taskName,
    required int effort,
  }) async {
    final household = _ref.read(activeHouseholdProvider);
    if (household == null) return;
    try {
      if (!await _isEnabled(household.id, AutomationRuleKey.cleaningToPoints)) {
        return;
      }
      final pts = pointsForCleaningEffort(effort);
      final pointId = await _ref
          .read(gamificationActionsProvider)
          .addPoints(
            source: ActivitySource.cleaning,
            points: pts,
            note: taskName,
          );
      await _ref
          .read(automationsRepositoryProvider)
          .recordRun(
            AutomationRun(
              id: newUuid(),
              householdId: household.id,
              ruleKey: AutomationRuleKey.cleaningToPoints,
              summary: '+$pts pts · $taskName',
              createdAt: _ref.read(clockProvider)(),
              sourceRefId: completionId,
              targetRefId: pointId,
            ),
          );
      _ref.invalidate(automationRunsProvider);
    } catch (_) {
      // Las automatizaciones no deben bloquear la acción principal del usuario.
    }
  }

  @override
  Future<void> onCleaningUndone({required String completionId}) async {
    await _revertPointRun(AutomationRuleKey.cleaningToPoints, completionId);
  }

  @override
  Future<void> onMaintenanceLogged({
    required String logId,
    required String taskTitle,
  }) async {
    final household = _ref.read(activeHouseholdProvider);
    if (household == null) return;
    try {
      if (!await _isEnabled(
        household.id,
        AutomationRuleKey.maintenanceToPoints,
      )) {
        return;
      }
      final pointId = await _ref
          .read(gamificationActionsProvider)
          .addPoints(
            source: ActivitySource.maintenance,
            points: maintenanceCompletionPoints,
            note: taskTitle,
          );
      await _ref
          .read(automationsRepositoryProvider)
          .recordRun(
            AutomationRun(
              id: newUuid(),
              householdId: household.id,
              ruleKey: AutomationRuleKey.maintenanceToPoints,
              summary: '+$maintenanceCompletionPoints pts · $taskTitle',
              createdAt: _ref.read(clockProvider)(),
              sourceRefId: logId,
              targetRefId: pointId,
            ),
          );
      _ref.invalidate(automationRunsProvider);
    } catch (_) {}
  }

  @override
  Future<void> onMaintenanceLogUndone({required String logId}) async {
    await _revertPointRun(AutomationRuleKey.maintenanceToPoints, logId);
  }

  @override
  Future<void> onMaintenanceTaskCreated({
    required String taskId,
    required String title,
    required DateTime firstDueOn,
  }) async {
    final household = _ref.read(activeHouseholdProvider);
    if (household == null) return;
    try {
      if (!await _isEnabled(
        household.id,
        AutomationRuleKey.maintenanceToCalendar,
      )) {
        return;
      }
      final day = DateTime(firstDueOn.year, firstDueOn.month, firstDueOn.day);
      await _ref
          .read(calendarActionsProvider)
          .create(
            EventDraft(
              title: title,
              start: day,
              end: day,
              allDay: true,
              category: EventCategory.home,
            ),
          );
      await _ref
          .read(automationsRepositoryProvider)
          .recordRun(
            AutomationRun(
              id: newUuid(),
              householdId: household.id,
              ruleKey: AutomationRuleKey.maintenanceToCalendar,
              summary: title,
              createdAt: _ref.read(clockProvider)(),
              sourceRefId: taskId,
            ),
          );
      _ref.invalidate(automationRunsProvider);
    } catch (_) {}
  }

  /// Envía los productos con pocas existencias de la despensa a Compras.
  /// Devuelve el nombre de la lista, o `null` si no había productos bajos.
  Future<String?> restockLowPantry() async {
    final household = _ref.read(activeHouseholdProvider);
    if (household == null) return null;
    if (!await _isEnabled(
      household.id,
      AutomationRuleKey.pantryLowToShopping,
    )) {
      return null;
    }
    final items = await _ref.read(pantryProvider.future);
    final now = _ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final low = items
        .where((i) => pantryAlertOf(i, today) == PantryAlert.low)
        .toList();
    if (low.isEmpty) return null;
    final listName = await _ref.read(shoppingListSinkProvider).addAll([
      for (final p in low) ShoppingRequest(p.name, unit: p.unit),
    ]);
    await _ref
        .read(automationsRepositoryProvider)
        .recordRun(
          AutomationRun(
            id: newUuid(),
            householdId: household.id,
            ruleKey: AutomationRuleKey.pantryLowToShopping,
            summary: '${low.length} → $listName',
            createdAt: now,
          ),
        );
    _ref.invalidate(automationRunsProvider);
    return listName;
  }

  Future<void> _revertPointRun(
    AutomationRuleKey key,
    String sourceRefId,
  ) async {
    final household = _ref.read(activeHouseholdProvider);
    if (household == null) return;
    try {
      final repo = _ref.read(automationsRepositoryProvider);
      final runs = await repo.fetchRuns(household.id);
      final match = findRunBySource(runs, key, sourceRefId);
      if (match == null) return;
      if (match.targetRefId != null) {
        await _ref
            .read(gamificationActionsProvider)
            .deletePoint(match.targetRefId!);
      }
      await repo.deleteRun(match.id);
      _ref.invalidate(automationRunsProvider);
    } catch (_) {}
  }
}
