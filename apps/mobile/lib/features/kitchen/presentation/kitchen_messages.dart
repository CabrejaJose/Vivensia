import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/contracts/shopping_list_sink.dart';
import '../../../design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../application/kitchen_providers.dart';
import '../domain/entities/kitchen.dart';
import '../domain/kitchen_rules.dart';
import '../domain/repositories/kitchen_repository.dart';

IconData locationIcon(PantryLocation l) => switch (l) {
  PantryLocation.pantry => LucideIcons.archive,
  PantryLocation.fridge => LucideIcons.refrigerator,
  PantryLocation.freezer => LucideIcons.snowflake,
  PantryLocation.other => LucideIcons.package,
};

IconData mealIcon(Meal m) => switch (m) {
  Meal.breakfast => LucideIcons.coffee,
  Meal.lunch => LucideIcons.sun,
  Meal.dinner => LucideIcons.moon,
};

extension KitchenMessages on AppLocalizations {
  String meal(Meal m) => switch (m) {
    Meal.breakfast => mealBreakfast,
    Meal.lunch => mealLunch,
    Meal.dinner => mealDinner,
  };

  String pantryLocation(PantryLocation l) => switch (l) {
    PantryLocation.pantry => locPantry,
    PantryLocation.fridge => locFridge,
    PantryLocation.freezer => locFreezer,
    PantryLocation.other => locOther,
  };

  String quantity(double? q, String? unit) {
    if (q == null) return unit ?? '';
    final n = (NumberFormat.decimalPattern(
      localeName,
    )..maximumFractionDigits = 2).format(q);
    return unit == null ? n : '$n $unit';
  }

  String ingredient(Ingredient i) {
    final q = quantity(i.quantity, i.unit);
    return q.isEmpty ? i.name : '$q ${i.name}';
  }

  String kitchenDay(DateTime d) {
    final s = DateFormat.MMMEd(localeName).format(d);
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }

  /// Texto del aviso de un producto, o `null`.
  String? pantryAlertLabel(PantryItem item, DateTime today) =>
      switch (pantryAlertOf(item, today)) {
        PantryAlert.expired => alertExpired,
        PantryAlert.expiringSoon => expiresInDays(daysToExpiry(item, today)!),
        PantryAlert.low => alertLow,
        null => null,
      };
}

VivBadgeTone pantryAlertTone(PantryAlert a) => switch (a) {
  PantryAlert.expired => VivBadgeTone.danger,
  PantryAlert.expiringSoon => VivBadgeTone.warning,
  PantryAlert.low => VivBadgeTone.info,
};

void showKitchenError(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(l10n.kitchenError)));
}

/// Envía ingredientes a la lista de compras e informa del resultado.
Future<void> sendToShopping(
  BuildContext context,
  WidgetRef ref,
  List<Ingredient> items,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final list = await ref.read(kitchenActionsProvider).addToShopping(items);
    messenger.showSnackBar(SnackBar(content: Text(l10n.addedToShopping(list))));
  } on ShoppingSinkFailure catch (e) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          e == ShoppingSinkFailure.noList
              ? l10n.noShoppingList
              : l10n.kitchenError,
        ),
      ),
    );
  } on KitchenFailure {
    messenger.showSnackBar(SnackBar(content: Text(l10n.kitchenError)));
  }
}
