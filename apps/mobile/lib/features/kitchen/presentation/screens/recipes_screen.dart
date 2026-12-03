import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/kitchen_providers.dart';
import '../../domain/entities/kitchen.dart';
import '../../domain/kitchen_rules.dart';
import '../widgets/kitchen_forms.dart';

/// Recetario del hogar con búsqueda y acceso al menú semanal.
class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final id = await showRecipeForm(context, ref);
    if (id != null && mounted) await context.push(AppRoutes.recipe(id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recipes = ref.watch(recipesProvider);
    final pantry = ref.watch(pantryProvider).value ?? const <PantryItem>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recipesTitle),
        actions: [
          IconButton(
            tooltip: l10n.mealPlanTitle,
            icon: const Icon(LucideIcons.calendarDays),
            onPressed: () => context.push(AppRoutes.mealPlan),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _add,
        icon: const Icon(LucideIcons.plus),
        label: Text(l10n.addRecipe),
      ),
      body: SafeArea(
        child: switch (recipes) {
          AsyncData(:final value) when value.isEmpty => VivEmptyState(
            icon: LucideIcons.chefHat,
            title: l10n.recipesEmptyTitle,
            message: l10n.recipesEmptyMessage,
            actionLabel: l10n.addRecipe,
            onAction: _add,
          ),
          AsyncData(:final value) => _list(context, value, pantry),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(recipesProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }

  Widget _list(
    BuildContext context,
    List<Recipe> all,
    List<PantryItem> pantry,
  ) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final query = normalizeName(_search.text);
    final shown = query.isEmpty
        ? all
        : all.where((r) => normalizeName(r.title).contains(query)).toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: VivSize.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            VivSpacing.screenGutter,
            0,
            VivSpacing.screenGutter,
            96,
          ),
          children: [
            VivTextField(
              label: l10n.recipeSearch,
              controller: _search,
              prefixIcon: LucideIcons.search,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: VivSpacing.lg),
            if (shown.isEmpty) VivNotice(message: l10n.recipeNoResults),
            for (final r in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: VivSpacing.md),
                child: VivCard(
                  onTap: () => context.push(AppRoutes.recipe(r.id)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: VivSpacing.xs,
                    children: [
                      Text(r.title, style: text.titleMedium),
                      if (r.description != null)
                        Text(
                          r.description!,
                          style: text.bodySmall?.copyWith(
                            color: viv.textSecondary,
                          ),
                        ),
                      const SizedBox(height: VivSpacing.xs),
                      Wrap(
                        spacing: VivSpacing.sm,
                        runSpacing: VivSpacing.xs,
                        children: [
                          VivBadge(
                            label: l10n.servingsCount(r.servings),
                            icon: LucideIcons.users,
                          ),
                          if (r.prepMinutes != null)
                            VivBadge(
                              label: l10n.minutesShort(r.prepMinutes!),
                              icon: LucideIcons.timer,
                            ),
                          Builder(
                            builder: (context) {
                              final missing = missingIngredients(
                                r,
                                pantry,
                              ).length;
                              return VivBadge(
                                label: l10n.missingCount(missing),
                                tone: missing == 0
                                    ? VivBadgeTone.success
                                    : VivBadgeTone.warning,
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
