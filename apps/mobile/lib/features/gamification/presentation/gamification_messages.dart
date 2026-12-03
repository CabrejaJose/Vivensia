import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/gamification.dart';

IconData activitySourceIcon(ActivitySource s) => switch (s) {
  ActivitySource.cleaning => LucideIcons.sprayCan,
  ActivitySource.shopping => LucideIcons.shoppingCart,
  ActivitySource.maintenance => LucideIcons.wrench,
  ActivitySource.cooking => LucideIcons.chefHat,
  ActivitySource.manual => LucideIcons.sparkles,
};

IconData companionStageIcon(CompanionStage s) => switch (s) {
  CompanionStage.seed => LucideIcons.sprout,
  CompanionStage.sprout => LucideIcons.sprout,
  CompanionStage.bloom => LucideIcons.flower2,
  CompanionStage.flourish => LucideIcons.trees,
};

VivBadgeTone companionStageTone(CompanionStage s) => switch (s) {
  CompanionStage.seed => VivBadgeTone.neutral,
  CompanionStage.sprout => VivBadgeTone.info,
  CompanionStage.bloom => VivBadgeTone.warning,
  CompanionStage.flourish => VivBadgeTone.success,
};

extension GamificationMessages on AppLocalizations {
  String companionStage(CompanionStage s) => switch (s) {
    CompanionStage.seed => companionStageSeed,
    CompanionStage.sprout => companionStageSprout,
    CompanionStage.bloom => companionStageBloom,
    CompanionStage.flourish => companionStageFlourish,
  };

  String activitySource(ActivitySource s) => switch (s) {
    ActivitySource.cleaning => sourceCleaning,
    ActivitySource.shopping => sourceShopping,
    ActivitySource.maintenance => sourceMaintenance,
    ActivitySource.cooking => sourceCooking,
    ActivitySource.manual => sourceManual,
  };

  String achievementLabel(AchievementId id) => switch (id) {
    AchievementId.firstStep => achFirstStep,
    AchievementId.weekStreak => achWeekStreak,
    AchievementId.teamEffort => achTeamEffort,
    AchievementId.centuryPoints => achCenturyPoints,
    AchievementId.balancedHome => achBalancedHome,
  };

  String activityDate(DateTime d) {
    final s = DateFormat.MMMd(localeName).format(d);
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }
}

void showGamificationError(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(l10n.gamificationError)));
}
