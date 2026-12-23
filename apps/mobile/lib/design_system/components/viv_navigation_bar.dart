import 'package:material_ui/material_ui.dart';

import '../theme/vivensia_colors.dart';
import '../tokens/tokens.dart';

/// Destino de la barra de navegación inferior.
@immutable
class VivNavDestination {
  const VivNavDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}

/// Barra de navegación inferior flotante estilo dock con borde hairline,
/// sombra suave e indicador animado de pestaña activa.
class VivNavigationBar extends StatelessWidget {
  const VivNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final List<VivNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final isDark = scheme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          VivSpacing.md,
          VivSpacing.xs,
          VivSpacing.md,
          VivSpacing.sm,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : scheme.surface,
            borderRadius: VivRadius.xxlAll,
            border: Border.all(
              color: isDark ? viv.cardHighlight : scheme.outlineVariant,
            ),
            boxShadow: isDark ? VivElevation.darkMedium : VivElevation.medium,
          ),
          child: ClipRRect(
            borderRadius: VivRadius.xxlAll,
            child: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              animationDuration: VivMotion.normal,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon ?? d.icon),
                    label: d.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
