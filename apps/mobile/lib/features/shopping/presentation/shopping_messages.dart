import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

IconData aisleIcon(String key) => switch (key) {
  'produce' => LucideIcons.apple,
  'bakery' => LucideIcons.croissant,
  'dairy' => LucideIcons.milk,
  'meat' => LucideIcons.beef,
  'pantry' => LucideIcons.package,
  'frozen' => LucideIcons.snowflake,
  'drinks' => LucideIcons.cupSoda,
  'cleaning' => LucideIcons.sprayCan,
  'personal' => LucideIcons.bath,
  'baby' => LucideIcons.baby,
  'pets' => LucideIcons.pawPrint,
  _ => LucideIcons.shoppingBasket,
};

extension ShoppingMessages on AppLocalizations {
  String aisle(String key) => switch (key) {
    'produce' => aisleProduce,
    'bakery' => aisleBakery,
    'dairy' => aisleDairy,
    'meat' => aisleMeat,
    'pantry' => aislePantry,
    'frozen' => aisleFrozen,
    'drinks' => aisleDrinks,
    'cleaning' => aisleCleaning,
    'personal' => aislePersonal,
    'baby' => aisleBaby,
    'pets' => aislePets,
    _ => aisleOther,
  };
}

/// "2 kg", "1,5 l", "6" (cantidad legible sin ceros sobrantes).
String formatQuantity(double? quantity, String? unit, String locale) {
  if (quantity == null) return unit ?? '';
  final text = quantity == quantity.roundToDouble()
      ? quantity.toInt().toString()
      : quantity.toString().replaceAll(
          '.',
          locale.startsWith('es') ? ',' : '.',
        );
  return unit == null || unit.isEmpty ? text : '$text $unit';
}
