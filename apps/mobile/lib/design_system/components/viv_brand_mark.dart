import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/vivensia_colors.dart';
import '../tokens/tokens.dart';

/// Marca de Vivensia: emblema con gradiente y profundidad + nombre localizado.
class VivBrandMark extends StatelessWidget {
  const VivBrandMark({required this.label, super.key, this.large = false});

  final String label;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final text = Theme.of(context).textTheme;
    final size = large ? 80.0 : 48.0;
    final radius = large ? VivRadius.xlAll : VivRadius.lgAll;

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: scheme.primary.withValues(alpha: 0.14),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.26),
                  blurRadius: large ? 28 : 14,
                  offset: Offset(0, large ? 10 : 5),
                ),
              ],
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [scheme.primary, viv.decorativeSage],
                ),
                borderRadius: BorderRadius.circular(
                  (large ? VivRadius.xl : VivRadius.lg) - 3,
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.24),
                ),
              ),
              child: Icon(
                LucideIcons.house,
                color: scheme.onPrimary,
                size: large ? VivSize.iconXl : VivSize.iconLg,
              ),
            ),
          ),
          const SizedBox(height: VivSpacing.md),
          Text(label, style: large ? text.headlineLarge : text.titleLarge),
        ],
      ),
    );
  }
}
