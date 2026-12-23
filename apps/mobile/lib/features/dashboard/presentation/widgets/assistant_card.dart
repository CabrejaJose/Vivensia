import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/navigation/app_module.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';

/// Acceso directo al asistente inteligente del hogar con estética destacada.
class AssistantCard extends StatelessWidget {
  const AssistantCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return VivCard(
      tone: VivCardTone.accent,
      onTap: () => context.push(AppModule.assistant.route),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: isDark ? 0.25 : 0.92),
              borderRadius: VivRadius.lgAll,
              border: Border.all(
                color: scheme.tertiary.withValues(alpha: 0.22),
              ),
            ),
            child: Icon(
              AppModule.assistant.icon,
              color: isDark ? scheme.onTertiaryContainer : scheme.tertiary,
            ),
          ),
          const SizedBox(width: VivSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.moduleAssistant,
                  style: text.titleMedium?.copyWith(
                    color: scheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.assistantPrompt,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onTertiaryContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: VivSpacing.sm),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: isDark ? 0.22 : 0.72),
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.arrowUpRight,
              size: VivSize.iconSm,
              color: scheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
