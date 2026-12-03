import 'entities/kitchen.dart';

/// Normaliza un nombre para comparar ("  Huevos " ≈ "huevo").
String normalizeName(String name) {
  var s = name.trim().toLowerCase();
  const accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u'};
  accents.forEach((k, v) => s = s.replaceAll(k, v));
  // Plurales simples: "limones" → "limon", "huevos" → "huevo", "eggs" → "egg".
  if (s.length > 4 && RegExp(r'[lnrdzj]es$').hasMatch(s)) {
    return s.substring(0, s.length - 2);
  }
  if (s.length > 3 && s.endsWith('s')) return s.substring(0, s.length - 1);
  return s;
}

const _units = {
  'g',
  'gr',
  'kg',
  'mg',
  'ml',
  'l',
  'cl',
  'oz',
  'lb',
  'taza',
  'tazas',
  'cup',
  'cups',
  'cda',
  'cdas',
  'cdta',
  'cdtas',
  'tbsp',
  'tsp',
  'lata',
  'latas',
  'can',
  'cans',
  'diente',
  'dientes',
  'unidad',
  'unidades',
  'paquete',
  'paquetes',
  'pizca',
  'pizcas',
};

/// Interpreta una línea de ingrediente: "200 g harina", "2 huevos",
/// "1,5 l leche", "1/2 taza de azúcar", "sal".
Ingredient parseIngredientLine(String line) {
  final parts = line.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return const Ingredient('');
  final qty = _parseQuantity(parts.first);
  if (qty == null) return Ingredient(line.trim());
  var rest = parts.skip(1).toList();
  String? unit;
  if (rest.length > 1 && _units.contains(rest.first.toLowerCase())) {
    unit = rest.first;
    rest = rest.skip(1).toList();
  }
  if (rest.length > 1 && (rest.first == 'de' || rest.first == 'of')) {
    rest = rest.skip(1).toList();
  }
  if (rest.isEmpty) return Ingredient(line.trim());
  return Ingredient(rest.join(' '), quantity: qty, unit: unit);
}

double? _parseQuantity(String s) {
  final fraction = RegExp(r'^(\d+)/(\d+)$').firstMatch(s);
  if (fraction != null) {
    final d = int.parse(fraction.group(2)!);
    return d == 0 ? null : int.parse(fraction.group(1)!) / d;
  }
  final v = double.tryParse(s.replaceAll(',', '.'));
  return v == null || v <= 0 ? null : v;
}

/// Ingredientes que no hay en la despensa (sin existencias).
List<Ingredient> missingIngredients(
  Recipe recipe,
  Iterable<PantryItem> pantry,
) {
  final available = {
    for (final p in pantry)
      if (p.quantity > 0) normalizeName(p.name),
  };
  return [
    for (final i in recipe.ingredients)
      if (!available.contains(normalizeName(i.name))) i,
  ];
}

/// Ajusta las cantidades a otro número de raciones.
List<Ingredient> scaleIngredients(Recipe recipe, int servings) {
  final factor = servings / recipe.servings;
  return [
    for (final i in recipe.ingredients)
      Ingredient(
        i.name,
        quantity: i.quantity == null ? null : i.quantity! * factor,
        unit: i.unit,
      ),
  ];
}

/// Lo que falta para cocinar todo lo planificado, sin repetir ingredientes.
List<Ingredient> missingForPlan(
  Iterable<MealPlanEntry> entries,
  Map<String, Recipe> recipes,
  Iterable<PantryItem> pantry,
) {
  final seen = <String>{};
  final result = <Ingredient>[];
  for (final e in entries) {
    final recipe = e.recipeId == null ? null : recipes[e.recipeId];
    if (recipe == null) continue;
    for (final i in missingIngredients(recipe, pantry)) {
      if (seen.add(normalizeName(i.name))) result.add(i);
    }
  }
  return result;
}

enum PantryAlert { expired, expiringSoon, low }

/// Aviso más importante de un producto (o `null`). "Pronto" = 3 días.
PantryAlert? pantryAlertOf(PantryItem item, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  if (item.expiresOn != null) {
    final days = item.expiresOn!.difference(day).inDays;
    if (days < 0) return PantryAlert.expired;
    if (days <= 3) return PantryAlert.expiringSoon;
  }
  if (item.lowThreshold != null && item.quantity <= item.lowThreshold!) {
    return PantryAlert.low;
  }
  return null;
}

/// Días que faltan para caducar (negativo si ya caducó).
int? daysToExpiry(PantryItem item, DateTime today) => item.expiresOn
    ?.difference(DateTime(today.year, today.month, today.day))
    .inDays;
