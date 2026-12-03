import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_error_screen.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/kitchen_providers.dart';
import '../../domain/entities/kitchen.dart';
import '../../domain/kitchen_rules.dart';
import '../../domain/repositories/kitchen_repository.dart';
import '../kitchen_messages.dart';
import '../widgets/kitchen_forms.dart';

/// Receta: ingredientes (ajustables por raciones) con lo que falta, y pasos.
class RecipeDetailScreen extends ConsumerStatefulWidget {
  const RecipeDetailScreen({required this.recipeId, super.key});

  final String recipeId;

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  int? _servings;

  Future<void> _delete(Recipe r) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showVivConfirmDialog(
      context,
      title: l10n.deleteRecipeConfirmTitle(r.title),
      message: l10n.deleteRecipeMessage,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(kitchenActionsProvider).deleteRecipe(r.id);
      if (mounted) context.pop();
    } on KitchenFailure {
      if (mounted) showKitchenError(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recipes = ref.watch(recipesProvider);
    final pantry = ref.watch(pantryProvider).value ?? const <PantryItem>[];
    final recipe = recipes.value
        ?.where((r) => r.id == widget.recipeId)
        .firstOrNull;
    if (recipes is AsyncLoading && recipe == null) {
      return Scaffold(body: VivLoadingState(label: l10n.loading));
    }
    if (recipe == null) return const RouteErrorScreen();

    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final servings = _servings ?? recipe.servings;
    final scaled = scaleIngredients(recipe, servings);
    final missingNames = {
      for (final i in missingIngredients(recipe, pantry)) normalizeName(i.name),
    };
    final missing = [
      for (final i in scaled)
        if (missingNames.contains(normalizeName(i.name))) i,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          IconButton(
            tooltip: l10n.editRecipe,
            icon: const Icon(LucideIcons.pencil),
            onPressed: () => showRecipeForm(context, ref, recipe: recipe),
          ),
          IconButton(
            tooltip: l10n.deleteRecipe,
            icon: const Icon(LucideIcons.trash2),
            onPressed: () => _delete(recipe),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: VivSize.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                VivSpacing.screenGutter,
                0,
                VivSpacing.screenGutter,
                VivSpacing.xxl,
              ),
              children: [
                if (recipe.description != null)
                  Text(
                    recipe.description!,
                    style: text.bodyLarge?.copyWith(color: viv.textSecondary),
                  ),
                const SizedBox(height: VivSpacing.md),
                Wrap(
                  spacing: VivSpacing.sm,
                  runSpacing: VivSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (recipe.prepMinutes != null)
                      VivBadge(
                        label: l10n.minutesShort(recipe.prepMinutes!),
                        icon: LucideIcons.timer,
                      ),
                    VivBadge(
                      label: l10n.missingCount(missing.length),
                      tone: missing.isEmpty
                          ? VivBadgeTone.success
                          : VivBadgeTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: VivSpacing.lg),
                VivCard(
                  tone: VivCardTone.tonal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: VivSpacing.lg,
                    vertical: VivSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.servingsCount(servings),
                          style: text.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.decreaseServings,
                        icon: const Icon(LucideIcons.minus),
                        onPressed: servings > 1
                            ? () => setState(() => _servings = servings - 1)
                            : null,
                      ),
                      IconButton(
                        tooltip: l10n.increaseServings,
                        icon: const Icon(LucideIcons.plus),
                        onPressed: servings < 50
                            ? () => setState(() => _servings = servings + 1)
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: VivSpacing.xl),
                VivSectionHeader(title: l10n.ingredientsLabel),
                const SizedBox(height: VivSpacing.sm),
                VivCard(
                  padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
                  child: Column(
                    children: [
                      for (final i in scaled)
                        Builder(
                          builder: (context) {
                            final isMissing = missingNames.contains(
                              normalizeName(i.name),
                            );
                            return VivListTile(
                              icon: isMissing
                                  ? LucideIcons.circleAlert
                                  : LucideIcons.circleCheck,
                              title: l10n.ingredient(i),
                              subtitle: isMissing
                                  ? l10n.notInPantry
                                  : l10n.inPantry,
                            );
                          },
                        ),
                    ],
                  ),
                ),
                if (missing.isNotEmpty) ...[
                  const SizedBox(height: VivSpacing.md),
                  VivButton(
                    label: l10n.addMissingToShopping,
                    icon: LucideIcons.shoppingCart,
                    variant: VivButtonVariant.secondary,
                    expand: true,
                    onPressed: () => sendToShopping(context, ref, missing),
                  ),
                ],
                if (recipe.steps.isNotEmpty) ...[
                  const SizedBox(height: VivSpacing.xl),
                  VivSectionHeader(title: l10n.stepsLabel),
                  const SizedBox(height: VivSpacing.sm),
                  for (var n = 0; n < recipe.steps.length; n++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: VivSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            child: Text(
                              '${n + 1}',
                              style: text.labelLarge?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: VivSpacing.md),
                          Expanded(
                            child: Text(recipe.steps[n], style: text.bodyLarge),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
