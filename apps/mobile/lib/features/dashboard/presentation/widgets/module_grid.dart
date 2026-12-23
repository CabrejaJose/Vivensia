import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/navigation/app_module.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/home_summary.dart';

/// Cuadrícula Bento asimétrica "Organiza tu hogar":
/// - Tarjetas destacadas anchas (Limpieza y Finanzas) con barra de progreso.
/// - Tarjetas compactas en cuadrícula para el resto de módulos.
class ModuleGrid extends StatelessWidget {
  const ModuleGrid({required this.summary, super.key});

  final HomeSummary summary;

  String _subtitle(AppLocalizations l10n, AppModule m) => switch (m) {
    AppModule.cleaning => l10n.demoPendingTasks(summary.pendingTasks),
    AppModule.finances => l10n.demoBudgetTitle,
    AppModule.shopping => l10n.demoProducts(summary.shoppingItems),
    AppModule.pantry => l10n.demoProducts(summary.pantryItems),
    AppModule.recipes => l10n.recipesSubtitle,
    AppModule.maintenance => l10n.demoUpcomingMaintenance(
      summary.upcomingMaintenance,
    ),
    AppModule.documents => l10n.documentsSubtitle,
    AppModule.family => l10n.demoFamilyMembers(summary.familyMembers),
    AppModule.calendar => l10n.demoUpcomingEvents(summary.upcomingEvents),
    _ => '',
  };

  double _featuredProgress(AppModule m) => switch (m) {
    AppModule.cleaning =>
      summary.pendingTasks == 0
          ? 1.0
          : (1.0 - (summary.pendingTasks / (summary.pendingTasks + 5))).clamp(
              0.2,
              0.92,
            ),
    AppModule.finances => 0.62,
    _ => 0.5,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const featured = [AppModule.cleaning, AppModule.finances];
    final compactModules = AppModule.householdFeatures
        .where((m) => !featured.contains(m))
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        final featuredCards = [
          for (var i = 0; i < featured.length; i++)
            _FeaturedBentoCard(
              module: featured[i],
              title: featured[i].label(l10n),
              subtitle: _subtitle(l10n, featured[i]),
              progress: _featuredProgress(featured[i]),
            ),
        ];

        final columns = wide ? 3 : 2;
        final tileWidth =
            (constraints.maxWidth - (columns - 1) * VivSpacing.md) / columns;
        final stackCompactTile = tileWidth < 185;
        final compactRows = <Widget>[];
        var rowIndex = 0;
        for (var i = 0; i < compactModules.length; i += columns) {
          final slice = compactModules.skip(i).take(columns).toList();
          compactRows.add(
            VivFadeSlideIn(
              index: rowIndex + 3,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = 0; j < columns; j++) ...[
                      if (j > 0) const SizedBox(width: VivSpacing.md),
                      Expanded(
                        child: j < slice.length
                            ? _CompactBentoTile(
                                module: slice[j],
                                title: slice[j].label(l10n),
                                subtitle: _subtitle(l10n, slice[j]),
                                stacked: stackCompactTile,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
          rowIndex++;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: VivSpacing.md,
          children: [
            VivFadeSlideIn(
              index: 2,
              child: wide
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: featuredCards[0]),
                          const SizedBox(width: VivSpacing.md),
                          Expanded(child: featuredCards[1]),
                        ],
                      ),
                    )
                  : Column(
                      spacing: VivSpacing.md,
                      children: featuredCards,
                    ),
            ),
            ...compactRows,
          ],
        );
      },
    );
  }
}

(Color bg, Color fg, Color border) _moduleAccentColors(
  AppModule module,
  ColorScheme scheme,
  VivensiaColors viv,
) => switch (module) {
  AppModule.cleaning => (
    viv.infoContainer,
    viv.onInfoContainer,
    viv.info.withValues(alpha: 0.22),
  ),
  AppModule.finances => (
    scheme.primaryContainer,
    scheme.onPrimaryContainer,
    scheme.primary.withValues(alpha: 0.22),
  ),
  AppModule.shopping => (
    viv.infoContainer,
    viv.onInfoContainer,
    viv.info.withValues(alpha: 0.22),
  ),
  AppModule.pantry => (
    viv.successContainer,
    viv.onSuccessContainer,
    viv.success.withValues(alpha: 0.22),
  ),
  AppModule.recipes => (
    scheme.tertiaryContainer,
    scheme.onTertiaryContainer,
    scheme.tertiary.withValues(alpha: 0.22),
  ),
  AppModule.maintenance => (
    scheme.primaryContainer,
    scheme.onPrimaryContainer,
    scheme.primary.withValues(alpha: 0.22),
  ),
  AppModule.documents => (
    viv.goldContainer,
    viv.onGoldContainer,
    viv.gold.withValues(alpha: 0.28),
  ),
  AppModule.family => (
    viv.successContainer,
    viv.onSuccessContainer,
    viv.success.withValues(alpha: 0.22),
  ),
  _ => (
    scheme.primaryContainer,
    scheme.onPrimaryContainer,
    scheme.primary.withValues(alpha: 0.22),
  ),
};

void _openModule(BuildContext context, AppModule module) {
  if (module.tabRoute != null) {
    context.go(module.route);
  } else {
    context.push(module.route);
  }
}

class _FeaturedBentoCard extends StatelessWidget {
  const _FeaturedBentoCard({
    required this.module,
    required this.title,
    required this.subtitle,
    required this.progress,
  });

  final AppModule module;
  final String title;
  final String subtitle;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final text = Theme.of(context).textTheme;
    final (badgeBg, badgeFg, badgeBorder) = _moduleAccentColors(
      module,
      scheme,
      viv,
    );

    return VivCard(
      onTap: () => _openModule(context, module),
      semanticLabel: '$title. $subtitle',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: badgeBorder),
                  ),
                  child: Icon(module.icon, size: VivSize.iconMd, color: badgeFg),
                ),
                const SizedBox(width: VivSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: text.bodySmall?.copyWith(
                          color: viv.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: VivSpacing.sm),
                Text(
                  '${(progress * 100).round()}%',
                  style: text.labelLarge?.copyWith(color: viv.link),
                ),
              ],
            ),
            const SizedBox(height: VivSpacing.md),
            VivProgressBar(value: progress),
          ],
        ),
      ),
    );
  }
}

class _CompactBentoTile extends StatelessWidget {
  const _CompactBentoTile({
    required this.module,
    required this.title,
    required this.subtitle,
    required this.stacked,
  });

  final AppModule module;
  final String title;
  final String subtitle;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final text = Theme.of(context).textTheme;
    final (badgeBg, badgeFg, badgeBorder) = _moduleAccentColors(
      module,
      scheme,
      viv,
    );

    final iconBox = Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: VivRadius.mdAll,
        border: Border.all(color: badgeBorder),
      ),
      child: Icon(module.icon, size: VivSize.iconMd, color: badgeFg),
    );
    final labels = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: text.titleSmall),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: text.bodySmall?.copyWith(color: viv.textSecondary),
        ),
      ],
    );

    return VivCard(
      padding: const EdgeInsets.all(VivSpacing.md),
      onTap: () => _openModule(context, module),
      semanticLabel: '$title. $subtitle',
      child: ExcludeSemantics(
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  iconBox,
                  const SizedBox(height: VivSpacing.sm),
                  labels,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  iconBox,
                  const SizedBox(width: VivSpacing.md),
                  Expanded(child: labels),
                ],
              ),
      ),
    );
  }
}
