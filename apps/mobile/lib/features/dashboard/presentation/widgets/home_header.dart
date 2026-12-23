import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/navigation/app_module.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/presentation/widgets/household_switcher_sheet.dart';
import '../../domain/greeting_period.dart';

/// Selector de hogar en píldora táctil, notificaciones y saludo expresivo.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    required this.householdName,
    required this.period,
    super.key,
    this.userName,
  });

  final String householdName;
  final GreetingPeriod period;

  /// Nombre del usuario con sesión (null en modo demo o sin perfil).
  final String? userName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final isDark = scheme.brightness == Brightness.dark;
    final name = userName?.trim();
    final hasName = name != null && name.isNotEmpty;
    final (greeting, icon) = switch (period) {
      GreetingPeriod.morning => (
        hasName ? l10n.greetingMorningNamed(name) : l10n.greetingMorning,
        LucideIcons.sun,
      ),
      GreetingPeriod.afternoon => (
        hasName ? l10n.greetingAfternoonNamed(name) : l10n.greetingAfternoon,
        LucideIcons.sunMedium,
      ),
      GreetingPeriod.evening => (
        hasName ? l10n.greetingEveningNamed(name) : l10n.greetingEvening,
        LucideIcons.moon,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  button: true,
                  hint: l10n.householdSwitcherHint,
                  child: VivPressableScale(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isDark
                            ? scheme.surfaceContainerHigh
                            : scheme.surface,
                        borderRadius: VivRadius.pillAll,
                        border: Border.all(color: scheme.outlineVariant),
                        boxShadow: isDark
                            ? VivElevation.darkLow
                            : VivElevation.low,
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        borderRadius: VivRadius.pillAll,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => showHouseholdSwitcher(context),
                          borderRadius: VivRadius.pillAll,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: VivSize.minTouchTarget,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                VivSpacing.sm,
                                VivSpacing.xs,
                                VivSpacing.md,
                                VivSpacing.xs,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      LucideIcons.house,
                                      size: VivSize.iconSm,
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(width: VivSpacing.sm),
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          l10n.myHousehold.toUpperCase(),
                                          style: text.labelSmall?.copyWith(
                                            color: viv.link,
                                            fontSize: 10,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          householdName,
                                          style: text.titleSmall,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: VivSpacing.xs),
                                  Icon(
                                    LucideIcons.chevronDown,
                                    size: VivSize.iconSm,
                                    color: viv.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: VivSpacing.sm),
            VivPressableScale(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark ? scheme.surfaceContainerHigh : scheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.outlineVariant),
                  boxShadow: isDark ? VivElevation.darkLow : VivElevation.low,
                ),
                child: IconButton(
                  tooltip: l10n.notifications,
                  icon: const Icon(LucideIcons.bell, size: VivSize.iconMd),
                  onPressed: () => context.push(AppModule.notifications.route),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: VivSpacing.xl),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Semantics(
                header: true,
                child: Text(greeting, style: text.headlineLarge),
              ),
            ),
            const SizedBox(width: VivSpacing.sm),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: viv.goldContainer,
                shape: BoxShape.circle,
                border: Border.all(color: viv.gold.withValues(alpha: 0.35)),
              ),
              child: Icon(icon, color: viv.gold, size: VivSize.iconMd),
            ),
          ],
        ),
        const SizedBox(height: VivSpacing.xs),
        Text(
          l10n.greetingSubtitle,
          style: text.bodyLarge?.copyWith(color: viv.textSecondary),
        ),
      ],
    );
  }
}
