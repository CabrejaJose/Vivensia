import '../entities/kitchen.dart';

enum KitchenFailure implements Exception {
  network,
  forbidden,
  invalidInput,
  unexpected,
}

/// Recetas, menú y despensa del hogar. Lanzan [KitchenFailure].
abstract interface class KitchenRepository {
  Future<List<Recipe>> fetchRecipes(String householdId);
  Future<void> createRecipe(Recipe recipe);
  Future<void> updateRecipe(Recipe recipe);
  Future<void> deleteRecipe(String recipeId);

  Future<List<MealPlanEntry>> fetchPlan(
    String householdId,
    DateTime from,
    DateTime to,
  );

  /// Asigna un plato a un día y comida (reemplaza el que hubiera).
  Future<void> setPlanEntry(String householdId, MealPlanEntry entry);
  Future<void> clearPlanEntry(String householdId, DateTime date, Meal meal);

  Future<List<PantryItem>> fetchPantry(String householdId);
  Future<void> savePantryItem(PantryItem item, {required bool isNew});
  Future<void> deletePantryItem(String itemId);
}
