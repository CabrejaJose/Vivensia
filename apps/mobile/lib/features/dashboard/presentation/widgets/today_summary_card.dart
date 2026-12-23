import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/home_summary.dart';

/// Tarjeta Hero "Tu hogar hoy" en azul-índigo eléctrico con anillo de progreso
/// animado y píldoras translúcidas interactivas (estilo Modern Bento).
class TodaySummaryCard extends StatelessWidget {
  const TodaySummaryCard({required this.summary, super.key});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final focusCount =
        summary.pendingTasks +
        summary.upcomingEvents +
        summary.upcomingMaintenance;
    final progress = focusCount == 0
        ? 1.0
        : (1.0 - (focusCount / (focusCount + 14))).clamp(0.2, 0.95);
    final onHero = viv.onHeroSurface;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [viv.heroSurfaceStart, viv.heroSurfaceEnd],
        ),
        borderRadius: VivRadius.xlAll,
        border: Border.all(color: onHero.withValues(alpha: 0.18)),
        boxShadow: VivElevation.high,
      ),
      child: Padding(
        padding: const EdgeInsets.all(VivSpacing.xl),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 310;
            final headline = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.todayEyebrow.toUpperCase(),
                  style: text.labelSmall?.copyWith(
                    color: onHero.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: VivSpacing.xs),
                Text(
                  focusCount == 0
                      ? l10n.todayAllGood
                      : l10n.todayAttentionNeeded(focusCount),
                  style: text.headlineSmall?.copyWith(color: onHero),
                ),
              ],
            );

            final ring = VivCircularProgressRing(
              value: progress,
              foregroundColor: onHero,
              size: compact ? 68 : 82,
              strokeWidth: compact ? 6 : 7,
            );

            final pills = Wrap(
              spacing: VivSpacing.sm,
              runSpacing: VivSpacing.sm,
              children: [
                _StatPill(
                  icon: LucideIcons.circleCheck,
                  count: summary.pendingTasks,
                  label: l10n.statTasks,
                  route: AppRoutes.tasks,
                ),
                _StatPill(
                  icon: LucideIcons.shoppingCart,
                  count: summary.shoppingItems,
                  label: l10n.statShopping,
                  route: AppRoutes.shopping,
                ),
                _StatPill(
                  icon: LucideIcons.calendarDays,
                  count: summary.upcomingEvents,
                  label: l10n.statEvents,
                  route: AppRoutes.agenda,
                ),
              ],
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: headline),
                    const SizedBox(width: VivSpacing.md),
                    ring,
                  ],
                ),
                const SizedBox(height: VivSpacing.lg),
                pills,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.count,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final int count;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final onHero = context.vivColors.onHeroSurface;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: l10n.statSemantics(label, count),
      child: VivPressableScale(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: onHero.withValues(alpha: 0.16),
            borderRadius: VivRadius.pillAll,
            border: Border.all(color: onHero.withValues(alpha: 0.24)),
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: VivRadius.pillAll,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: VivRadius.pillAll,
              onTap: () => context.go(route),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: VivSize.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: VivSpacing.md,
                    vertical: VivSpacing.sm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: VivSize.iconSm, color: onHero),
                      const SizedBox(width: VivSpacing.xs),
                      VivAnimatedCount(
                        value: count,
                        style: text.labelLarge?.copyWith(color: onHero),
                      ),
                      const SizedBox(width: VivSpacing.xs),
                      Flexible(
                        child: Text(
                          label,
                          style: text.labelMedium?.copyWith(
                            color: onHero.withValues(alpha: 0.92),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
