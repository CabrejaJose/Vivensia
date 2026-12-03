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
import '../../domain/repositories/kitchen_repository.dart';
import '../kitchen_messages.dart';

/// Menú de la semana: desayuno, almuerzo y cena de lunes a domingo.
class MealPlanScreen extends ConsumerWidget {
  const MealPlanScreen({super.key});

  Future<void> _editSlot(
    BuildContext context,
    WidgetRef ref,
    DateTime day,
    Meal meal,
    List<Recipe> recipes,
    MealPlanEntry? current,
  ) {
    final l10n = AppLocalizations.of(context);
    final free = TextEditingController(
      text: current?.recipeId == null ? current?.title : null,
    );
    Future<void> run(Future<void> Function() action) async {
      try {
        await action();
      } on KitchenFailure {
        if (context.mounted) showKitchenError(context);
      }
    }

    return showVivBottomSheet<void>(
      context,
      title: l10n.planMealTitle(l10n.meal(meal), l10n.kitchenDay(day)),
      builder: (sheet) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final r in recipes)
              VivListTile(
                icon: r.id == current?.recipeId
                    ? LucideIcons.circleCheck
                    : LucideIcons.chefHat,
                title: r.title,
                onTap: () {
                  Navigator.of(sheet).pop();
                  run(
                    () => ref
                        .read(kitchenActionsProvider)
                        .planMeal(day, meal, recipeId: r.id),
                  );
                },
              ),
            const SizedBox(height: VivSpacing.lg),
            VivTextField(
              label: l10n.planFreeTextLabel,
              controller: free,
              textInputAction: TextInputAction.done,
              onSubmitted: (v) {
                if (v.trim().isEmpty) return;
                Navigator.of(sheet).pop();
                run(
                  () => ref
                      .read(kitchenActionsProvider)
                      .planMeal(day, meal, title: v),
                );
              },
            ),
            const SizedBox(height: VivSpacing.md),
            VivButton(
              label: l10n.save,
              expand: true,
              onPressed: () {
                if (free.text.trim().isEmpty) return;
                Navigator.of(sheet).pop();
                run(
                  () => ref
                      .read(kitchenActionsProvider)
                      .planMeal(day, meal, title: free.text),
                );
              },
            ),
            if (current != null) ...[
              const SizedBox(height: VivSpacing.sm),
              VivButton(
                label: l10n.planClear,
                variant: VivButtonVariant.tertiary,
                expand: true,
                onPressed: () {
                  Navigator.of(sheet).pop();
                  run(
                    () => ref.read(kitchenActionsProvider).clearMeal(day, meal),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final monday = ref.watch(planWeekProvider);
    final plan = ref.watch(weekPlanProvider);
    final recipes = ref.watch(recipesProvider).value ?? const <Recipe>[];
    final pantry = ref.watch(pantryProvider).value ?? const <PantryItem>[];
    final byId = {for (final r in recipes) r.id: r};
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    final entries = plan.value ?? const <MealPlanEntry>[];
    final missing = missingForPlan(entries, byId, pantry);

    MealPlanEntry? entryFor(DateTime d, Meal m) => entries
        .where(
          (e) =>
              e.meal == m &&
              e.date.year == d.year &&
              e.date.month == d.month &&
              e.date.day == d.day,
        )
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mealPlanTitle)),
      body: SafeArea(
        child: switch (plan) {
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(weekPlanProvider),
          ),
          AsyncLoading() when !plan.hasValue => VivLoadingState(
            label: l10n.loading,
          ),
          _ => Center(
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
                  Row(
                    children: [
                      IconButton(
                        tooltip: l10n.previousWeek,
                        icon: const Icon(LucideIcons.chevronLeft),
                        onPressed: () =>
                            ref.read(planWeekProvider.notifier).shift(-1),
                      ),
                      Expanded(
                        child: Text(
                          l10n.timeRange(
                            l10n.kitchenDay(days.first),
                            l10n.kitchenDay(days.last),
                          ),
                          textAlign: TextAlign.center,
                          style: text.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.nextWeek,
                        icon: const Icon(LucideIcons.chevronRight),
                        onPressed: () =>
                            ref.read(planWeekProvider.notifier).shift(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: VivSpacing.sm),
                  if (missing.isEmpty)
                    VivNotice(
                      message: l10n.weekNothingMissing,
                      tone: VivNoticeTone.success,
                    )
                  else
                    VivButton(
                      label:
                          '${l10n.weekMissingToShopping} (${missing.length})',
                      icon: LucideIcons.shoppingCart,
                      variant: VivButtonVariant.secondary,
                      expand: true,
                      onPressed: () => sendToShopping(context, ref, missing),
                    ),
                  for (final d in days) ...[
                    const SizedBox(height: VivSpacing.lg),
                    VivSectionHeader(title: l10n.kitchenDay(d)),
                    const SizedBox(height: VivSpacing.sm),
                    VivCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: VivSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          for (final m in Meal.values)
                            Builder(
                              builder: (context) {
                                final e = entryFor(d, m);
                                final recipe = e?.recipeId == null
                                    ? null
                                    : byId[e!.recipeId];
                                final dish = recipe?.title ?? e?.title;
                                return InkWell(
                                  onTap: () =>
                                      _editSlot(context, ref, d, m, recipes, e),
                                  onLongPress: recipe == null
                                      ? null
                                      : () => context.push(
                                          AppRoutes.recipe(recipe.id),
                                        ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: VivSpacing.lg,
                                      vertical: VivSpacing.md,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          mealIcon(m),
                                          size: VivSize.iconMd,
                                          color: viv.textSecondary,
                                        ),
                                        const SizedBox(width: VivSpacing.md),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                l10n.meal(m),
                                                style: text.bodySmall?.copyWith(
                                                  color: viv.textSecondary,
                                                ),
                                              ),
                                              Text(
                                                dish ?? l10n.planEmptySlot,
                                                style: dish == null
                                                    ? text.bodyLarge?.copyWith(
                                                        color:
                                                            viv.textSecondary,
                                                      )
                                                    : text.bodyLarge,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        },
      ),
    );
  }
}
