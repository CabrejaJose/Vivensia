import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/integrations/shopping_bridge.dart';
import '../../../core/contracts/shopping_list_sink.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/ids.dart';
import '../../households/application/household_providers.dart';
import '../data/repositories/in_memory_kitchen_repository.dart';
import '../domain/entities/kitchen.dart';
import '../domain/kitchen_rules.dart';
import '../domain/repositories/kitchen_repository.dart';

final kitchenRepositoryProvider = Provider<KitchenRepository>(
  (ref) => InMemoryKitchenRepository.demo(clock: ref.read(clockProvider)),
);

DateTime _today(Ref ref) {
  final n = ref.read(clockProvider)();
  return DateTime(n.year, n.month, n.day);
}

final recipesProvider = FutureProvider<List<Recipe>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(kitchenRepositoryProvider).fetchRecipes(household.id);
}, retry: (retryCount, error) => null);

final pantryProvider = FutureProvider<List<PantryItem>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(kitchenRepositoryProvider).fetchPantry(household.id);
}, retry: (retryCount, error) => null);

/// Lunes de la semana del menú que se está viendo.
class PlanWeekController extends Notifier<DateTime> {
  @override
  DateTime build() {
    final t = _today(ref);
    return t.subtract(Duration(days: t.weekday - DateTime.monday));
  }

  void shift(int weeks) =>
      state = DateTime(state.year, state.month, state.day + 7 * weeks);
}

final planWeekProvider = NotifierProvider<PlanWeekController, DateTime>(
  PlanWeekController.new,
);

final weekPlanProvider = FutureProvider<List<MealPlanEntry>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  final monday = ref.watch(planWeekProvider);
  return ref
      .watch(kitchenRepositoryProvider)
      .fetchPlan(
        household.id,
        monday,
        DateTime(monday.year, monday.month, monday.day + 7),
      );
}, retry: (retryCount, error) => null);

/// Productos con aviso (caducados, por caducar o con pocas existencias).
final pantryAlertCountProvider = Provider<int?>((ref) {
  final items = ref.watch(pantryProvider).value;
  if (items == null) return null;
  final today = _today(ref);
  return items.where((i) => pantryAlertOf(i, today) != null).length;
});

/// Casos de uso de cocina. Lanzan [KitchenFailure] o [ShoppingSinkFailure].
class KitchenActions {
  KitchenActions(this._ref);

  final Ref _ref;

  KitchenRepository get _repo => _ref.read(kitchenRepositoryProvider);

  String get _householdId {
    final h = _ref.read(activeHouseholdProvider);
    if (h == null) throw KitchenFailure.forbidden;
    return h.id;
  }

  Future<String> saveRecipe({
    String? id,
    required String title,
    String? description,
    required int servings,
    int? prepMinutes,
    required List<Ingredient> ingredients,
    required List<String> steps,
  }) async {
    final recipe = Recipe(
      id: id ?? newUuid(),
      householdId: _householdId,
      title: title.trim(),
      description: description?.trim().isEmpty ?? true
          ? null
          : description!.trim(),
      servings: servings,
      prepMinutes: prepMinutes,
      ingredients: [
        for (final i in ingredients)
          if (i.name.trim().isNotEmpty) i,
      ],
      steps: [
        for (final s in steps)
          if (s.trim().isNotEmpty) s.trim(),
      ],
    );
    if (id == null) {
      await _repo.createRecipe(recipe);
    } else {
      await _repo.updateRecipe(recipe);
    }
    _ref.invalidate(recipesProvider);
    return recipe.id;
  }

  Future<void> deleteRecipe(String id) async {
    await _repo.deleteRecipe(id);
    _ref
      ..invalidate(recipesProvider)
      ..invalidate(weekPlanProvider);
  }

  Future<void> planMeal(
    DateTime date,
    Meal meal, {
    String? recipeId,
    String? title,
  }) async {
    await _repo.setPlanEntry(
      _householdId,
      MealPlanEntry(
        id: newUuid(),
        date: date,
        meal: meal,
        recipeId: recipeId,
        title: title?.trim(),
      ),
    );
    _ref.invalidate(weekPlanProvider);
  }

  Future<void> clearMeal(DateTime date, Meal meal) async {
    await _repo.clearPlanEntry(_householdId, date, meal);
    _ref.invalidate(weekPlanProvider);
  }

  Future<void> savePantryItem(PantryItem item, {required bool isNew}) async {
    await _repo.savePantryItem(
      isNew
          ? PantryItem(
              id: newUuid(),
              householdId: _householdId,
              name: item.name,
              quantity: item.quantity,
              unit: item.unit,
              location: item.location,
              expiresOn: item.expiresOn,
              lowThreshold: item.lowThreshold,
            )
          : item,
      isNew: isNew,
    );
    _ref.invalidate(pantryProvider);
  }

  /// Suma o resta existencias (nunca por debajo de 0).
  Future<void> adjustQuantity(PantryItem item, double delta) async {
    final q = item.quantity + delta;
    await savePantryItem(item.copyWith(quantity: q < 0 ? 0 : q), isNew: false);
  }

  Future<void> deletePantryItem(String id) async {
    await _repo.deletePantryItem(id);
    _ref.invalidate(pantryProvider);
  }

  /// Añade ingredientes a la lista de compras. Devuelve el nombre de la lista.
  Future<String> addToShopping(List<Ingredient> items) =>
      _ref.read(shoppingListSinkProvider).addAll([
        for (final i in items)
          ShoppingRequest(i.name, quantity: i.quantity, unit: i.unit),
      ]);

  /// Productos de la despensa con pocas existencias → lista de compras.
  Future<String> restockLow(List<PantryItem> items) =>
      addToShopping([for (final p in items) Ingredient(p.name, unit: p.unit)]);
}

final kitchenActionsProvider = Provider<KitchenActions>(KitchenActions.new);
