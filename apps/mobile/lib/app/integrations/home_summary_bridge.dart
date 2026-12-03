import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/clock.dart';
import '../../core/utils/household_time.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/domain/auth_status.dart';
import '../../features/calendar/application/calendar_providers.dart';
import '../../features/calendar/domain/calendar_rules.dart';
import '../../features/calendar/domain/entities/calendar_event.dart';
import '../../features/cleaning/application/cleaning_providers.dart';
import '../../features/cleaning/domain/cleaning_status.dart';
import '../../features/dashboard/domain/entities/home_summary.dart';
import '../../features/dashboard/domain/repositories/home_summary_repository.dart';
import '../../features/documents/application/documents_providers.dart';
import '../../features/documents/domain/documents_rules.dart';
import '../../features/documents/domain/entities/document_item.dart';
import '../../features/households/application/household_providers.dart';
import '../../features/households/domain/entities/household.dart';
import '../../features/kitchen/application/kitchen_providers.dart';
import '../../features/kitchen/domain/entities/kitchen.dart';
import '../../features/maintenance/application/maintenance_providers.dart';
import '../../features/maintenance/domain/entities/maintenance.dart';
import '../../features/maintenance/domain/maintenance_rules.dart';
import '../../features/shopping/application/shopping_providers.dart';

/// Construye el repositorio de resumen de Inicio agregando los módulos reales
/// del hogar activo sin acoplar `features/dashboard` al resto de features.
HomeSummaryRepository buildLiveHomeSummaryRepository(Ref ref) {
  // Suscripciones reactivas para actualizar Inicio ante cambios en cualquier módulo.
  ref.watch(activeHouseholdProvider);
  ref.watch(activeMembersProvider);
  ref.watch(cleaningDataProvider.select((v) => v.value));
  ref.watch(shoppingListsProvider.select((v) => v.value));
  final activeList = ref.watch(activeListProvider);
  if (activeList != null) {
    ref.watch(listItemsProvider(activeList.id).select((v) => v.value));
  }
  ref.watch(calendarEventsProvider.select((v) => v.value));
  ref.watch(pantryProvider.select((v) => v.value));
  ref.watch(recipesProvider.select((v) => v.value));
  ref.watch(maintenanceTasksProvider.select((v) => v.value));
  ref.watch(documentsProvider.select((v) => v.value));
  ref.watch(clockProvider);

  return _LiveHomeSummaryRepository(ref);
}

class _LiveHomeSummaryRepository implements HomeSummaryRepository {
  _LiveHomeSummaryRepository(this._ref);

  final Ref _ref;

  @override
  Future<HomeSummary> fetchSummary() async {
    final auth = await _ref.read(authStatusProvider.future);
    final households = await _ref.read(myHouseholdsProvider.future);
    final selectedId = await _ref.read(activeHouseholdIdProvider.future);
    final household = households.isEmpty
        ? null
        : households.firstWhere(
            (h) => h.id == selectedId,
            orElse: () => households.first,
          );

    if (household == null) {
      return HomeSummary(
        pendingTasks: 0,
        shoppingItems: 0,
        upcomingEvents: 0,
        pantryItems: 0,
        upcomingMaintenance: 0,
        familyMembers: 0,
        isDemo: auth is! AuthSignedIn,
      );
    }

    final now = _ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final householdTime = HouseholdTime(household.timeZone);
    final localToday = householdTime.today(now);

    final results = await Future.wait<Object?>([
      _ref.read(cleaningDataProvider.future),
      _pendingShoppingCount(),
      _ref.read(calendarEventsProvider.future),
      _ref.read(pantryProvider.future),
      _ref.read(recipesProvider.future),
      _ref.read(maintenanceTasksProvider.future),
      _ref.read(documentsProvider.future),
      _ref.read(householdMembersProvider(household.id).future),
    ]);

    final cleaning = results[0] as CleaningData?;
    final shoppingPending = results[1]! as int;
    final events = results[2]! as List<CalendarEvent>;
    final pantry = results[3]! as List<PantryItem>;
    final recipes = results[4]! as List<Recipe>;
    final maintenance = results[5]! as List<MaintenanceTask>;
    final documents = results[6]! as List<DocumentItem>;
    final members = results[7]! as List<HouseholdMember>;

    final pendingTasks = cleaning == null
        ? 0
        : cleaning.tasks
              .where((t) => cleaningStateOf(t, now).needsAttention)
              .length;
    final todayEvents = occurrencesOn(
      events,
      localToday,
      householdTime.toLocal,
    ).length;

    return HomeSummary(
      pendingTasks: pendingTasks,
      shoppingItems: shoppingPending,
      upcomingEvents: todayEvents,
      pantryItems: pantry.length,
      upcomingMaintenance: attentionCount(maintenance, today),
      familyMembers: members.length,
      recipesCount: recipes.length,
      documentAlerts: documentAlertCount(documents, today),
      isDemo: household.isDemo,
    );
  }

  Future<int> _pendingShoppingCount() async {
    final lists = await _ref.read(shoppingListsProvider.future);
    if (lists.isEmpty) return 0;
    final selectedId = _ref.read(selectedListIdProvider);
    final list = lists.firstWhere(
      (l) => l.id == selectedId,
      orElse: () => lists.first,
    );
    final items = await _ref
        .read(shoppingRepositoryProvider)
        .watchItems(list.id)
        .first;
    return items.where((i) => !i.isChecked).length;
  }
}
