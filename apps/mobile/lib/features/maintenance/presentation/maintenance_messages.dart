import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/money.dart';
import '../../../design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/maintenance.dart';
import '../domain/maintenance_rules.dart';

IconData assetCategoryIcon(AssetCategory c) => switch (c) {
  AssetCategory.appliance => LucideIcons.refrigerator,
  AssetCategory.vehicle => LucideIcons.car,
  AssetCategory.electronics => LucideIcons.laptop,
  AssetCategory.home => LucideIcons.house,
  AssetCategory.other => LucideIcons.wrench,
};

VivBadgeTone maintenanceStatusTone(MaintenanceStatus s) => switch (s) {
  MaintenanceStatus.overdue => VivBadgeTone.danger,
  MaintenanceStatus.dueSoon => VivBadgeTone.warning,
  MaintenanceStatus.upcoming => VivBadgeTone.info,
  MaintenanceStatus.done => VivBadgeTone.success,
};

VivBadgeTone warrantyStatusTone(WarrantyStatus s) => switch (s) {
  WarrantyStatus.expired => VivBadgeTone.danger,
  WarrantyStatus.expiringSoon => VivBadgeTone.warning,
  WarrantyStatus.active => VivBadgeTone.success,
  WarrantyStatus.none => VivBadgeTone.neutral,
};

extension MaintenanceMessages on AppLocalizations {
  String assetCategory(AssetCategory c) => switch (c) {
    AssetCategory.appliance => assetCatAppliance,
    AssetCategory.vehicle => assetCatVehicle,
    AssetCategory.electronics => assetCatElectronics,
    AssetCategory.home => assetCatHome,
    AssetCategory.other => assetCatOther,
  };

  String maintenanceDate(DateTime d) {
    final s = DateFormat.yMMMd(localeName).format(d);
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }

  String maintenanceFrequency(int? months) =>
      months == null ? maintenanceOneTime : maintenanceEveryMonths(months);

  String maintenanceStatusLabel(MaintenanceTask task, DateTime today) {
    final status = maintenanceStatusOf(task, today);
    final days = daysUntilDue(task, today);
    return switch (status) {
      MaintenanceStatus.overdue => maintenanceOverdueDays(-(days ?? 0)),
      MaintenanceStatus.dueSoon => maintenanceDueInDays(days ?? 0),
      MaintenanceStatus.upcoming => maintenanceNextDue(
        maintenanceDate(nextDueOf(task)!),
      ),
      MaintenanceStatus.done => maintenanceDone,
    };
  }

  String? warrantyLabel(HomeAsset asset, DateTime today) =>
      switch (warrantyStatusOf(asset, today)) {
        WarrantyStatus.none => null,
        WarrantyStatus.active => warrantyActive,
        WarrantyStatus.expiringSoon => warrantyExpiringSoon,
        WarrantyStatus.expired => warrantyExpired,
      };

  String maintenanceMoney(int cents, String currency) =>
      Money(cents, currency).format(localeName);
}

void showMaintenanceError(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(l10n.maintenanceError)));
}
