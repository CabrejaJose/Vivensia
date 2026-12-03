import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/shopping_providers.dart';
import '../../domain/entities/shopping.dart';
import '../../domain/repositories/shopping_repository.dart';
import '../../domain/shopping_rules.dart';
import '../shopping_messages.dart';

/// Editar un producto de la lista (cantidad, unidad, precio, pasillo, nota).
Future<void> showItemForm(
  BuildContext context,
  WidgetRef ref, {
  required ShoppingItem item,
  required String currency,
}) {
  final l10n = AppLocalizations.of(context);
  final locale = l10n.localeName;
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: item.name);
  final qty = TextEditingController(
    text: item.quantity == null
        ? ''
        : formatQuantity(item.quantity, null, locale),
  );
  final unit = TextEditingController(text: item.unit);
  final price = TextEditingController(
    text: item.priceCents == null
        ? ''
        : Money(item.priceCents!, currency).toDecimalString(),
  );
  final note = TextEditingController(text: item.note);
  var category = item.category;

  double? parseQty(String v) =>
      v.trim().isEmpty ? null : double.tryParse(v.trim().replaceAll(',', '.'));

  return showVivBottomSheet<void>(
    context,
    title: l10n.editItem,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VivTextField(
                label: l10n.itemNameLabel,
                controller: name,
                prefixIcon: LucideIcons.shoppingBasket,
                validator: (v) => validateShoppingName(v ?? '') == null
                    ? null
                    : l10n.errorNameRequired2,
              ),
              const SizedBox(height: VivSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: VivTextField(
                      label: l10n.itemQuantityLabel,
                      controller: qty,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      validator: (v) {
                        if ((v ?? '').trim().isEmpty) return null;
                        final q = parseQty(v!);
                        return q == null || q <= 0
                            ? l10n.errorQuantityInvalid
                            : null;
                      },
                    ),
                  ),
                  const SizedBox(width: VivSpacing.md),
                  Expanded(
                    child: VivTextField(
                      label: l10n.itemUnitLabel,
                      controller: unit,
                      inputFormatters: [LengthLimitingTextInputFormatter(12)],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: VivSpacing.lg),
              VivTextField(
                label: l10n.itemPriceLabel(currency),
                controller: price,
                prefixIcon: LucideIcons.coins,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                validator: (v) =>
                    (v ?? '').trim().isEmpty || Money.parseCents(v!) != null
                    ? null
                    : l10n.errorPriceInvalid,
              ),
              const SizedBox(height: VivSpacing.lg),
              VivTextField(
                label: l10n.itemNoteLabel,
                controller: note,
                inputFormatters: [LengthLimitingTextInputFormatter(140)],
              ),
              const SizedBox(height: VivSpacing.lg),
              VivSectionHeader(title: l10n.itemAisleLabel),
              const SizedBox(height: VivSpacing.sm),
              VivChoiceChips<String>(
                selected: category,
                onSelected: (v) => setState(() => category = v),
                options: [
                  for (final key in aisleKeys)
                    VivOption(
                      value: key,
                      label: l10n.aisle(key),
                      icon: aisleIcon(key),
                    ),
                ],
              ),
              const SizedBox(height: VivSpacing.xl),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final q = parseQty(qty.text);
                  final p = price.text.trim().isEmpty
                      ? null
                      : Money.parseCents(price.text);
                  Navigator.of(sheet).pop();
                  try {
                    await ref
                        .read(shoppingActionsProvider)
                        .update(
                          item.copyWith(
                            name: name.text.trim(),
                            quantity: q,
                            clearQuantity: q == null,
                            unit: unit.text.trim().isEmpty
                                ? null
                                : unit.text.trim(),
                            clearUnit: unit.text.trim().isEmpty,
                            priceCents: p,
                            clearPrice: p == null,
                            note: note.text.trim(),
                            category: category,
                          ),
                        );
                  } on ShoppingFailure {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.shoppingError)),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: VivSpacing.sm),
              VivButton(
                label: l10n.deleteItem,
                icon: LucideIcons.trash2,
                variant: VivButtonVariant.tertiary,
                expand: true,
                onPressed: () {
                  Navigator.of(sheet).pop();
                  ref.read(shoppingActionsProvider).delete(item.id);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Pide un nombre (nueva lista o renombrar).
Future<String?> askListName(
  BuildContext context, {
  String? initial,
  required String title,
}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: initial ?? l10n.listNameDefault);
  return showVivBottomSheet<String>(
    context,
    title: title,
    builder: (sheet) => Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VivTextField(
            label: l10n.listNameLabel,
            controller: name,
            prefixIcon: LucideIcons.listChecks,
            validator: (v) => validateShoppingName(v ?? '', max: 60) == null
                ? null
                : l10n.errorNameRequired2,
          ),
          const SizedBox(height: VivSpacing.xl),
          VivButton(
            label: l10n.save,
            expand: true,
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(sheet).pop(name.text.trim());
              }
            },
          ),
        ],
      ),
    ),
  );
}
