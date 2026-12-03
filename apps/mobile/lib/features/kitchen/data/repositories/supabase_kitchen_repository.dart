import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/kitchen.dart';
import '../../domain/repositories/kitchen_repository.dart';

/// Cocina en Supabase. RLS limita todo al hogar del usuario.
class SupabaseKitchenRepository implements KitchenRepository {
  SupabaseKitchenRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on KitchenFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' || 'PGRST116' => KitchenFailure.forbidden,
        '23514' ||
        '23503' ||
        '23505' ||
        '22P02' ||
        '22008' => KitchenFailure.invalidInput,
        _ => KitchenFailure.unexpected,
      };
    } on SocketException {
      throw KitchenFailure.network;
    } on TimeoutException {
      throw KitchenFailure.network;
    } catch (_) {
      throw KitchenFailure.unexpected;
    }
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static double? _num(Object? v) => switch (v) {
    null => null,
    final num n => n.toDouble(),
    final String s => double.tryParse(s),
    _ => null,
  };

  static Recipe _recipe(Map<String, dynamic> r) {
    final ingredients =
        [...(r['recipe_ingredients'] as List<dynamic>? ?? const [])]..sort(
          (a, b) => ((a as Map)['position'] as int).compareTo(
            (b as Map)['position'] as int,
          ),
        );
    final steps = [...(r['recipe_steps'] as List<dynamic>? ?? const [])]
      ..sort(
        (a, b) => ((a as Map)['position'] as int).compareTo(
          (b as Map)['position'] as int,
        ),
      );
    return Recipe(
      id: r['id'] as String,
      householdId: r['household_id'] as String,
      title: r['title'] as String,
      description: r['description'] as String?,
      servings: r['servings'] as int,
      prepMinutes: r['prep_minutes'] as int?,
      ingredients: [
        for (final i in ingredients.cast<Map<String, dynamic>>())
          Ingredient(
            i['name'] as String,
            quantity: _num(i['quantity']),
            unit: i['unit'] as String?,
          ),
      ],
      steps: [
        for (final s in steps.cast<Map<String, dynamic>>()) s['body'] as String,
      ],
    );
  }

  Future<void> _replaceParts(Recipe r) async {
    await _client.from('recipe_ingredients').delete().eq('recipe_id', r.id);
    await _client.from('recipe_steps').delete().eq('recipe_id', r.id);
    if (r.ingredients.isNotEmpty) {
      await _client.from('recipe_ingredients').insert([
        for (var i = 0; i < r.ingredients.length; i++)
          {
            'household_id': r.householdId,
            'recipe_id': r.id,
            'position': i,
            'name': r.ingredients[i].name,
            'quantity': r.ingredients[i].quantity,
            'unit': r.ingredients[i].unit,
          },
      ]);
    }
    if (r.steps.isNotEmpty) {
      await _client.from('recipe_steps').insert([
        for (var i = 0; i < r.steps.length; i++)
          {
            'household_id': r.householdId,
            'recipe_id': r.id,
            'position': i,
            'body': r.steps[i],
          },
      ]);
    }
  }

  Map<String, dynamic> _recipeFields(Recipe r) => {
    'title': r.title.trim(),
    'description': r.description,
    'servings': r.servings,
    'prep_minutes': r.prepMinutes,
  };

  @override
  Future<List<Recipe>> fetchRecipes(String householdId) => _guard(() async {
    final rows = await _client
        .from('recipes')
        .select(
          '*, recipe_ingredients(name, quantity, unit, position), recipe_steps(body, position)',
        )
        .eq('household_id', householdId)
        .order('title');
    return rows.map(_recipe).toList();
  });

  @override
  Future<void> createRecipe(Recipe r) => _guard(() async {
    await _client.from('recipes').insert({
      'id': r.id,
      'household_id': r.householdId,
      ..._recipeFields(r),
    });
    await _replaceParts(r);
  });

  @override
  Future<void> updateRecipe(Recipe r) => _guard(() async {
    await _client.from('recipes').update(_recipeFields(r)).eq('id', r.id);
    await _replaceParts(r);
  });

  @override
  Future<void> deleteRecipe(String recipeId) => _guard(() async {
    await _client.from('recipes').delete().eq('id', recipeId);
  });

  @override
  Future<List<MealPlanEntry>> fetchPlan(
    String householdId,
    DateTime from,
    DateTime to,
  ) => _guard(() async {
    final rows = await _client
        .from('meal_plan_entries')
        .select()
        .eq('household_id', householdId)
        .gte('plan_date', _date(from))
        .lt('plan_date', _date(to))
        .order('plan_date');
    return [
      for (final r in rows)
        MealPlanEntry(
          id: r['id'] as String,
          date: DateTime.parse(r['plan_date'] as String),
          meal: Meal.values.byName(r['meal'] as String),
          recipeId: r['recipe_id'] as String?,
          title: r['title'] as String?,
        ),
    ];
  });

  @override
  Future<void> setPlanEntry(String householdId, MealPlanEntry e) =>
      _guard(() async {
        await clearPlanEntry(householdId, e.date, e.meal);
        await _client.from('meal_plan_entries').insert({
          'id': e.id,
          'household_id': householdId,
          'plan_date': _date(e.date),
          'meal': e.meal.name,
          'recipe_id': e.recipeId,
          'title': e.title,
        });
      });

  @override
  Future<void> clearPlanEntry(String householdId, DateTime date, Meal meal) =>
      _guard(() async {
        await _client
            .from('meal_plan_entries')
            .delete()
            .eq('household_id', householdId)
            .eq('plan_date', _date(date))
            .eq('meal', meal.name);
      });

  @override
  Future<List<PantryItem>> fetchPantry(String householdId) => _guard(() async {
    final rows = await _client
        .from('pantry_items')
        .select()
        .eq('household_id', householdId)
        .order('name');
    return [
      for (final r in rows)
        PantryItem(
          id: r['id'] as String,
          householdId: r['household_id'] as String,
          name: r['name'] as String,
          quantity: _num(r['quantity']) ?? 0,
          unit: r['unit'] as String?,
          location:
              PantryLocation.values.asNameMap()[r['location']] ??
              PantryLocation.other,
          expiresOn: r['expires_on'] == null
              ? null
              : DateTime.parse(r['expires_on'] as String),
          lowThreshold: _num(r['low_threshold']),
        ),
    ];
  });

  @override
  Future<void> savePantryItem(PantryItem p, {required bool isNew}) =>
      _guard(() async {
        final fields = {
          'name': p.name.trim(),
          'quantity': p.quantity,
          'unit': p.unit,
          'location': p.location.name,
          'expires_on': p.expiresOn == null ? null : _date(p.expiresOn!),
          'low_threshold': p.lowThreshold,
        };
        if (isNew) {
          await _client.from('pantry_items').insert({
            'id': p.id,
            'household_id': p.householdId,
            ...fields,
          });
        } else {
          await _client.from('pantry_items').update(fields).eq('id', p.id);
        }
      });

  @override
  Future<void> deletePantryItem(String itemId) => _guard(() async {
    await _client.from('pantry_items').delete().eq('id', itemId);
  });
}
