import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../../households/domain/entities/household.dart';
import '../domain/cleaning_status.dart';

/// Tipos de habitación con su icono (la clave se guarda en `rooms.icon`).
const roomIconKeys = [
  'kitchen',
  'bathroom',
  'living',
  'bedroom',
  'laundry',
  'garden',
  'office',
  'garage',
  'kids',
  'pets',
  'other',
];

IconData roomIcon(String? key) => switch (key) {
  'kitchen' => LucideIcons.cookingPot,
  'bathroom' => LucideIcons.bath,
  'living' => LucideIcons.sofa,
  'bedroom' => LucideIcons.bedDouble,
  'laundry' => LucideIcons.washingMachine,
  'garden' => LucideIcons.trees,
  'office' => LucideIcons.laptop,
  'garage' => LucideIcons.car,
  'kids' => LucideIcons.baby,
  'pets' => LucideIcons.dog,
  _ => LucideIcons.house,
};

extension CleaningMessages on AppLocalizations {
  String roomType(String key) => switch (key) {
    'kitchen' => roomKitchenType,
    'bathroom' => roomBathroomType,
    'living' => roomLivingType,
    'bedroom' => roomBedroomType,
    'laundry' => roomLaundryType,
    'garden' => roomGardenType,
    'office' => roomOfficeType,
    'garage' => roomGarageType,
    'kids' => roomKidsType,
    'pets' => roomPetsType,
    _ => roomOtherType,
  };

  String frequency(int days) => switch (days) {
    1 => frequencyDaily,
    7 => frequencyWeekly,
    14 => frequencyBiweekly,
    30 => frequencyMonthly,
    90 => frequencyQuarterly,
    _ => frequencyEveryDays(days),
  };

  String level(CleaningLevel level) => switch (level) {
    CleaningLevel.fresh => levelFresh,
    CleaningLevel.soon => levelSoon,
    CleaningLevel.due => levelDue,
    CleaningLevel.overdue => levelOverdue,
  };

  String effort(int value) => switch (value) {
    1 => effortLight,
    3 => effortHeavy,
    _ => effortMedium,
  };

  String? cleaningNameError(CleaningNameError? e) =>
      e == null ? null : errorNameRequired2;

  String dateTime(DateTime d) =>
      DateFormat.MMMd(localeName).add_Hm().format(d.toLocal());

  /// Nombre visible de un integrante (tú → nombre del perfil o "Tú").
  String memberName(
    HouseholdMember? m, {
    required String? myId,
    required String? myName,
  }) {
    if (m == null) return assigneeNobody;
    if (m.userId == myId) return myName ?? memberYou;
    return m.displayName ?? memberNoName;
  }
}

VivBadgeTone levelTone(CleaningLevel level) => switch (level) {
  CleaningLevel.fresh => VivBadgeTone.success,
  CleaningLevel.soon => VivBadgeTone.neutral,
  CleaningLevel.due => VivBadgeTone.warning,
  CleaningLevel.overdue => VivBadgeTone.danger,
};
