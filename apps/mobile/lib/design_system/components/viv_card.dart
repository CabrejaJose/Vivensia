import 'package:material_ui/material_ui.dart';

import '../theme/vivensia_colors.dart';
import '../tokens/tokens.dart';
import 'viv_motion.dart';

enum VivCardTone { surface, tonal, accent }

/// Tarjeta base de Vivensia con profundidad táctil, borde hairline sutil,
/// degradados atmosféricos en tonos destacados y micro-escala al pulsar.
class VivCard extends StatelessWidget {
  const VivCard({
    required this.child,
    super.key,
    this.onTap,
    this.padding = const EdgeInsets.all(VivSpacing.lg),
    this.tone = VivCardTone.surface,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final VivCardTone tone;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final isDark = scheme.brightness == Brightness.dark;

    final (
      Color background,
      Gradient? gradient,
      Color border,
      Color foreground,
      List<BoxShadow> shadow,
    ) = switch (tone) {
      VivCardTone.surface => (
        scheme.surface,
        null,
        scheme.outlineVariant,
        viv.textPrimary,
        isDark ? VivElevation.darkLow : VivElevation.low,
      ),
      VivCardTone.tonal => (
        scheme.primaryContainer,
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [viv.heroGradientStart, viv.heroGradientEnd],
        ),
        isDark ? viv.cardHighlight : scheme.primary.withValues(alpha: 0.14),
        scheme.onPrimaryContainer,
        isDark ? VivElevation.darkLow : VivElevation.low,
      ),
      VivCardTone.accent => (
        scheme.tertiaryContainer,
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [viv.accentGradientStart, viv.accentGradientEnd],
        ),
        isDark ? viv.cardHighlight : scheme.tertiary.withValues(alpha: 0.18),
        scheme.onTertiaryContainer,
        isDark ? VivElevation.darkLow : VivElevation.low,
      ),
    };

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? background : null,
        gradient: gradient,
        borderRadius: VivRadius.xlAll,
        border: Border.all(color: border),
        boxShadow: shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: VivRadius.xlAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: VivRadius.xlAll,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: foreground),
            child: IconTheme.merge(
              data: IconThemeData(color: foreground),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: VivPressableScale(enabled: onTap != null, child: card),
    );
  }
}
