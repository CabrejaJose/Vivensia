import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/kitchen_providers.dart';
import '../../domain/entities/kitchen.dart';
import '../../domain/kitchen_rules.dart';
import '../../domain/repositories/kitchen_repository.dart';
import '../kitchen_messages.dart';

double? _parseQty(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

String _qtyText(double? q) {
  if (q == null) return '';
  return q == q.roundToDouble() ? q.toInt().toString() : q.toString();
}

/// Crear o editar una receta. Devuelve el id guardado.
Future<String?> showRecipeForm(
  BuildContext context,
  WidgetRef ref, {
  Recipe? recipe,
}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController(text: recipe?.title);
  final description = TextEditingController(text: recipe?.description);
  final servings = TextEditingController(text: '${recipe?.servings ?? 2}');
  final minutes = TextEditingController(
    text: recipe?.prepMinutes?.toString() ?? '',
  );
  final ingredients = TextEditingController(
    text: recipe?.ingredients
        .map(
          (i) => [
            if (i.quantity != null) _qtyText(i.quantity),
            ?i.unit,
            i.name,
          ].join(' '),
        )
        .join('\n'),
  );
  final steps = TextEditingController(text: recipe?.steps.join('\n'));
  final digits = [FilteringTextInputFormatter.digitsOnly];

  return showVivBottomSheet<String>(
    context,
    title: recipe == null ? l10n.addRecipe : l10n.editRecipe,
    builder: (sheet) => SingleChildScrollView(
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: VivSpacing.lg,
          children: [
            VivTextField(
              label: l10n.recipeTitleLabel,
              controller: title,
              prefixIcon: LucideIcons.chefHat,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l10n.errorNameRequired2 : null,
            ),
            VivTextField(
              label: l10n.recipeDescriptionLabel,
              controller: description,
              maxLines: 2,
            ),
            VivTextField(
              label: l10n.servingsLabel,
              controller: servings,
              prefixIcon: LucideIcons.users,
              keyboardType: TextInputType.number,
              inputFormatters: digits,
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return n == null || n < 1 || n > 50
                    ? l10n.pantryErrorQuantity
                    : null;
              },
            ),
            VivTextField(
              label: l10n.prepMinutesLabel,
              controller: minutes,
              prefixIcon: LucideIcons.timer,
              keyboardType: TextInputType.number,
              inputFormatters: digits,
            ),
            VivTextField(
              label: l10n.ingredientsLabel,
              helperText: l10n.ingredientsHint,
              controller: ingredients,
              maxLines: 6,
            ),
            VivTextField(
              label: l10n.stepsLabel,
              helperText: l10n.stepsHint,
              controller: steps,
              maxLines: 6,
            ),
            VivButton(
              label: l10n.save,
              expand: true,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final navigator = Navigator.of(sheet);
                try {
                  final id = await ref
                      .read(kitchenActionsProvider)
                      .saveRecipe(
                        id: recipe?.id,
                        title: title.text,
                        description: description.text,
                        servings: int.parse(servings.text),
                        prepMinutes: int.tryParse(minutes.text),
                        ingredients: ingredients.text
                            .split('\n')
                            .map(parseIngredientLine)
                            .toList(),
                        steps: steps.text.split('\n'),
                      );
                  navigator.pop(id);
                } on KitchenFailure {
                  navigator.pop();
                  if (context.mounted) showKitchenError(context);
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

/// Crear o editar un producto de la despensa.
Future<void> showPantryForm(
  BuildContext context,
  WidgetRef ref, {
  PantryItem? item,
}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: item?.name);
  final quantity = TextEditingController(text: _qtyText(item?.quantity ?? 1));
  final unit = TextEditingController(text: item?.unit);
  final low = TextEditingController(text: _qtyText(item?.lowThreshold));
  var location = item?.location ?? PantryLocation.pantry;
  var expires = item?.expiresOn;
  final decimals = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

  return showVivBottomSheet<void>(
    context,
    title: item == null ? l10n.addPantryItem : l10n.editPantryItem,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: VivSpacing.lg,
            children: [
              VivTextField(
                label: l10n.pantryNameLabel,
                controller: name,
                prefixIcon: LucideIcons.package,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.errorNameRequired2 : null,
              ),
              VivTextField(
                label: l10n.pantryQuantityLabel,
                controller: quantity,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: decimals,
                validator: (v) {
                  final q = _parseQty(v ?? '');
                  return q == null || q < 0 ? l10n.pantryErrorQuantity : null;
                },
              ),
              VivTextField(label: l10n.pantryUnitLabel, controller: unit),
              VivSectionHeader(title: l10n.pantryLocationLabel),
              VivChoiceChips<PantryLocation>(
                selected: location,
                onSelected: (v) => setState(() => location = v),
                options: [
                  for (final l in PantryLocation.values)
                    VivOption(
                      value: l,
                      label: l10n.pantryLocation(l),
                      icon: locationIcon(l),
                    ),
                ],
              ),
              VivListTile(
                icon: LucideIcons.calendarDays,
                title: l10n.expiresOnLabel,
                subtitle: expires == null
                    ? l10n.noExpiry
                    : l10n.kitchenDay(expires!),
                showChevron: true,
                onTap: () async {
                  final now = ref.read(clockProvider)();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: expires ?? now,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => expires = picked);
                },
              ),
              if (expires != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () => setState(() => expires = null),
                    child: Text(l10n.clearDate),
                  ),
                ),
              VivTextField(
                label: l10n.lowThresholdLabel,
                controller: low,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: decimals,
              ),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.of(sheet).pop();
                  final draft = PantryItem(
                    id: item?.id ?? '',
                    householdId: item?.householdId ?? '',
                    name: name.text.trim(),
                    quantity: _parseQty(quantity.text)!,
                    unit: unit.text.trim().isEmpty ? null : unit.text.trim(),
                    location: location,
                    expiresOn: expires,
                    lowThreshold: _parseQty(low.text),
                  );
                  try {
                    await ref
                        .read(kitchenActionsProvider)
                        .savePantryItem(draft, isNew: item == null);
                  } on KitchenFailure {
                    if (context.mounted) showKitchenError(context);
                  }
                },
              ),
              if (item != null)
                VivButton(
                  label: l10n.deletePantryItem,
                  variant: VivButtonVariant.destructive,
                  expand: true,
                  onPressed: () async {
                    Navigator.of(sheet).pop();
                    try {
                      await ref
                          .read(kitchenActionsProvider)
                          .deletePantryItem(item.id);
                    } on KitchenFailure {
                      if (context.mounted) showKitchenError(context);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
