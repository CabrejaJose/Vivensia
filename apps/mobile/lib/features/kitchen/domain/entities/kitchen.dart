class Ingredient {
  const Ingredient(this.name, {this.quantity, this.unit});

  final String name;
  final double? quantity;
  final String? unit;
}

class Recipe {
  const Recipe({
    required this.id,
    required this.householdId,
    required this.title,
    this.description,
    this.servings = 2,
    this.prepMinutes,
    this.ingredients = const [],
    this.steps = const [],
  });

  final String id;
  final String householdId;
  final String title;
  final String? description;
  final int servings;
  final int? prepMinutes;
  final List<Ingredient> ingredients;
  final List<String> steps;
}

enum Meal { breakfast, lunch, dinner }

/// Plato del menú: una receta o un texto libre ("Sobras", "Pizza").
class MealPlanEntry {
  const MealPlanEntry({
    required this.id,
    required this.date,
    required this.meal,
    this.recipeId,
    this.title,
  });

  final String id;
  final DateTime date;
  final Meal meal;
  final String? recipeId;
  final String? title;
}

enum PantryLocation { pantry, fridge, freezer, other }

class PantryItem {
  const PantryItem({
    required this.id,
    required this.householdId,
    required this.name,
    this.quantity = 1,
    this.unit,
    this.location = PantryLocation.pantry,
    this.expiresOn,
    this.lowThreshold,
  });

  final String id;
  final String householdId;
  final String name;
  final double quantity;
  final String? unit;
  final PantryLocation location;
  final DateTime? expiresOn;
  final double? lowThreshold;

  PantryItem copyWith({
    String? name,
    double? quantity,
    String? unit,
    PantryLocation? location,
    DateTime? expiresOn,
    double? lowThreshold,
    bool clearExpiry = false,
    bool clearThreshold = false,
  }) => PantryItem(
    id: id,
    householdId: householdId,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    unit: unit ?? this.unit,
    location: location ?? this.location,
    expiresOn: clearExpiry ? null : (expiresOn ?? this.expiresOn),
    lowThreshold: clearThreshold ? null : (lowThreshold ?? this.lowThreshold),
  );
}
