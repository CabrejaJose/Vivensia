import '../../domain/entities/kitchen.dart';
import '../../domain/repositories/kitchen_repository.dart';

/// Cocina en memoria: modo demostración y pruebas.
class InMemoryKitchenRepository implements KitchenRepository {
  InMemoryKitchenRepository();

  /// Recetario, menú y despensa de ejemplo alrededor de "hoy".
  factory InMemoryKitchenRepository.demo({DateTime Function()? clock}) {
    final repo = InMemoryKitchenRepository();
    final now = (clock ?? DateTime.now)();
    final today = DateTime(now.year, now.month, now.day);
    DateTime day(int d) => DateTime(today.year, today.month, today.day + d);
    const h = 'demo-household';

    repo._recipes['demo-r-tortilla'] = const Recipe(
      id: 'demo-r-tortilla',
      householdId: h,
      title: 'Tortilla de patatas',
      description: 'Clásica, jugosa por dentro.',
      servings: 4,
      prepMinutes: 40,
      ingredients: [
        Ingredient('Huevos', quantity: 6),
        Ingredient('Patatas', quantity: 500, unit: 'g'),
        Ingredient('Cebolla', quantity: 1),
        Ingredient('Aceite de oliva', quantity: 100, unit: 'ml'),
        Ingredient('Sal'),
      ],
      steps: [
        'Pelar y cortar las patatas y la cebolla en láminas finas.',
        'Freírlas a fuego medio hasta que estén tiernas.',
        'Batir los huevos, mezclar y cuajar la tortilla por ambos lados.',
      ],
    );
    repo._recipes['demo-r-arroz'] = const Recipe(
      id: 'demo-r-arroz',
      householdId: h,
      title: 'Arroz con pollo',
      servings: 4,
      prepMinutes: 50,
      ingredients: [
        Ingredient('Arroz', quantity: 2, unit: 'tazas'),
        Ingredient('Pollo', quantity: 800, unit: 'g'),
        Ingredient('Pimiento', quantity: 1),
        Ingredient('Caldo de pollo', quantity: 1, unit: 'l'),
      ],
      steps: [
        'Dorar el pollo troceado.',
        'Sofreír el pimiento, añadir el arroz y el caldo.',
        'Cocinar 20 minutos a fuego bajo.',
      ],
    );
    repo._recipes['demo-r-ensalada'] = const Recipe(
      id: 'demo-r-ensalada',
      householdId: h,
      title: 'Ensalada de aguacate',
      servings: 2,
      prepMinutes: 10,
      ingredients: [
        Ingredient('Aguacates', quantity: 2),
        Ingredient('Tomates', quantity: 2),
        Ingredient('Limón', quantity: 1),
      ],
      steps: ['Cortar todo en dados y aliñar con limón y sal.'],
    );

    void plan(int d, Meal meal, {String? recipe, String? title}) {
      final e = MealPlanEntry(
        id: 'demo-plan-$d-${meal.name}',
        date: day(d),
        meal: meal,
        recipeId: recipe,
        title: title,
      );
      repo._plan[e.id] = e;
    }

    plan(0, Meal.dinner, recipe: 'demo-r-tortilla');
    plan(1, Meal.lunch, recipe: 'demo-r-arroz');
    plan(1, Meal.dinner, title: 'Sobras');
    plan(2, Meal.dinner, recipe: 'demo-r-ensalada');

    void pantry(
      String id,
      String name,
      double qty, {
      String? unit,
      PantryLocation location = PantryLocation.pantry,
      int? expiresIn,
      double? low,
    }) {
      repo._pantry[id] = PantryItem(
        id: id,
        householdId: h,
        name: name,
        quantity: qty,
        unit: unit,
        location: location,
        expiresOn: expiresIn == null ? null : day(expiresIn),
        lowThreshold: low,
      );
    }

    pantry(
      'demo-p-huevos',
      'Huevos',
      12,
      location: PantryLocation.fridge,
      expiresIn: 10,
      low: 4,
    );
    pantry('demo-p-patatas', 'Patatas', 2, unit: 'kg');
    pantry('demo-p-arroz', 'Arroz', 1, unit: 'kg', low: 1);
    pantry(
      'demo-p-leche',
      'Leche',
      1,
      unit: 'l',
      location: PantryLocation.fridge,
      expiresIn: 2,
    );
    pantry(
      'demo-p-yogur',
      'Yogur natural',
      4,
      location: PantryLocation.fridge,
      expiresIn: -1,
    );
    pantry('demo-p-sal', 'Sal', 1, unit: 'kg');
    pantry('demo-p-aceite', 'Aceite de oliva', 1, unit: 'l');
    pantry(
      'demo-p-guisantes',
      'Guisantes',
      1,
      unit: 'paquete',
      location: PantryLocation.freezer,
      expiresIn: 90,
    );
    return repo;
  }

  final Map<String, Recipe> _recipes = {};
  final Map<String, MealPlanEntry> _plan = {};
  final Map<String, PantryItem> _pantry = {};
  final Map<String, String> _planHousehold = {};
  int _seq = 0;

  KitchenFailure? nextFailure;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _validateRecipe(Recipe r) {
    final t = r.title.trim();
    if (t.isEmpty || t.length > 120 || r.servings < 1 || r.servings > 50) {
      throw KitchenFailure.invalidInput;
    }
  }

  @override
  Future<List<Recipe>> fetchRecipes(String householdId) async {
    _check();
    return _recipes.values.where((r) => r.householdId == householdId).toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  }

  @override
  Future<void> createRecipe(Recipe recipe) async {
    _check();
    _validateRecipe(recipe);
    if (_recipes.containsKey(recipe.id)) throw KitchenFailure.invalidInput;
    _recipes[recipe.id] = recipe;
  }

  @override
  Future<void> updateRecipe(Recipe recipe) async {
    _check();
    _validateRecipe(recipe);
    if (!_recipes.containsKey(recipe.id)) throw KitchenFailure.forbidden;
    _recipes[recipe.id] = recipe;
  }

  @override
  Future<void> deleteRecipe(String recipeId) async {
    _check();
    _recipes.remove(recipeId);
    _plan.removeWhere((_, e) => e.recipeId == recipeId);
  }

  bool _inHousehold(MealPlanEntry e, String householdId) =>
      (_planHousehold[e.id] ?? 'demo-household') == householdId;

  @override
  Future<List<MealPlanEntry>> fetchPlan(
    String householdId,
    DateTime from,
    DateTime to,
  ) async {
    _check();
    return _plan.values
        .where(
          (e) =>
              _inHousehold(e, householdId) &&
              !e.date.isBefore(from) &&
              e.date.isBefore(to),
        )
        .toList()
      ..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.meal.index.compareTo(b.meal.index);
      });
  }

  @override
  Future<void> setPlanEntry(String householdId, MealPlanEntry entry) async {
    _check();
    if (entry.recipeId == null && (entry.title?.trim().isEmpty ?? true)) {
      throw KitchenFailure.invalidInput;
    }
    _plan.removeWhere(
      (_, e) =>
          _inHousehold(e, householdId) &&
          _sameDay(e.date, entry.date) &&
          e.meal == entry.meal,
    );
    _plan[entry.id] = entry;
    _planHousehold[entry.id] = householdId;
  }

  @override
  Future<void> clearPlanEntry(
    String householdId,
    DateTime date,
    Meal meal,
  ) async {
    _check();
    _plan.removeWhere(
      (_, e) =>
          _inHousehold(e, householdId) &&
          _sameDay(e.date, date) &&
          e.meal == meal,
    );
  }

  @override
  Future<List<PantryItem>> fetchPantry(String householdId) async {
    _check();
    return _pantry.values.where((p) => p.householdId == householdId).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Future<void> savePantryItem(PantryItem item, {required bool isNew}) async {
    _check();
    final name = item.name.trim();
    if (name.isEmpty || name.length > 80 || item.quantity < 0) {
      throw KitchenFailure.invalidInput;
    }
    final id = isNew && item.id.isEmpty ? 'pantry-${++_seq}' : item.id;
    if (!isNew && !_pantry.containsKey(id)) throw KitchenFailure.forbidden;
    _pantry[id] = PantryItem(
      id: id,
      householdId: item.householdId,
      name: name,
      quantity: item.quantity,
      unit: item.unit,
      location: item.location,
      expiresOn: item.expiresOn,
      lowThreshold: item.lowThreshold,
    );
  }

  @override
  Future<void> deletePantryItem(String itemId) async {
    _check();
    _pantry.remove(itemId);
  }
}
