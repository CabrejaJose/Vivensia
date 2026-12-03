import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/features/kitchen/domain/entities/kitchen.dart';
import 'package:vivensia/features/kitchen/domain/kitchen_rules.dart';

PantryItem p(String name, {double qty = 1, DateTime? expires, double? low}) =>
    PantryItem(
      id: name,
      householdId: 'h',
      name: name,
      quantity: qty,
      expiresOn: expires,
      lowThreshold: low,
    );

void main() {
  test('normalizeName compara sin mayúsculas, tildes ni plurales simples', () {
    expect(normalizeName('  Huevos '), normalizeName('huevo'));
    expect(normalizeName('Limones'), normalizeName('limón'));
    expect(normalizeName('Tomates'), normalizeName('tomate'));
    expect(normalizeName('Eggs'), normalizeName('egg'));
    expect(normalizeName('Sal'), 'sal');
  });

  test('parseIngredientLine entiende cantidad, unidad y "de"', () {
    final a = parseIngredientLine('200 g harina');
    expect((a.quantity, a.unit, a.name), (200.0, 'g', 'harina'));
    final b = parseIngredientLine('2 huevos');
    expect((b.quantity, b.unit, b.name), (2.0, null, 'huevos'));
    final c = parseIngredientLine('1/2 taza de azúcar');
    expect((c.quantity, c.unit, c.name), (0.5, 'taza', 'azúcar'));
    final d = parseIngredientLine('1,5 l leche');
    expect((d.quantity, d.unit, d.name), (1.5, 'l', 'leche'));
    final e = parseIngredientLine('sal al gusto');
    expect((e.quantity, e.name), (null, 'sal al gusto'));
  });

  const tortilla = Recipe(
    id: 't',
    householdId: 'h',
    title: 'Tortilla',
    servings: 4,
    ingredients: [
      Ingredient('Huevos', quantity: 6),
      Ingredient('Patatas', quantity: 500, unit: 'g'),
      Ingredient('Cebolla', quantity: 1),
    ],
  );

  test(
    'missingIngredients ignora lo que hay y cuenta lo agotado como falta',
    () {
      final missing = missingIngredients(tortilla, [
        p('huevo'),
        p('Patatas', qty: 0),
      ]);
      expect(missing.map((i) => i.name), ['Patatas', 'Cebolla']);
    },
  );

  test('scaleIngredients ajusta a otras raciones', () {
    final scaled = scaleIngredients(tortilla, 2);
    expect(scaled.map((i) => i.quantity), [3, 250, 0.5]);
  });

  test('missingForPlan une lo que falta sin repetir', () {
    final entries = [
      MealPlanEntry(
        id: '1',
        date: DateTime(2026, 11, 24),
        meal: Meal.dinner,
        recipeId: 't',
      ),
      MealPlanEntry(
        id: '2',
        date: DateTime(2026, 11, 25),
        meal: Meal.dinner,
        recipeId: 't',
      ),
      MealPlanEntry(
        id: '3',
        date: DateTime(2026, 11, 25),
        meal: Meal.lunch,
        title: 'Sobras',
      ),
    ];
    final missing = missingForPlan(entries, {'t': tortilla}, [p('Huevos')]);
    expect(missing.map((i) => i.name), ['Patatas', 'Cebolla']);
  });

  test('pantryAlertOf: caducado, pronto, pocas existencias', () {
    final today = DateTime(2026, 11, 24, 9);
    expect(
      pantryAlertOf(p('a', expires: DateTime(2026, 11, 23)), today),
      PantryAlert.expired,
    );
    expect(
      pantryAlertOf(p('b', expires: DateTime(2026, 11, 27)), today),
      PantryAlert.expiringSoon,
    );
    expect(
      pantryAlertOf(p('c', expires: DateTime(2026, 11, 28)), today),
      isNull,
    );
    expect(pantryAlertOf(p('d', qty: 1, low: 1), today), PantryAlert.low);
    expect(pantryAlertOf(p('e', qty: 2, low: 1), today), isNull);
    expect(daysToExpiry(p('f', expires: DateTime(2026, 11, 24)), today), 0);
  });
}
