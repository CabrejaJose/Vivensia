import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';

/// Configuración general de la app: apariencia, notificaciones, hogar y versión.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final household = ref.watch(activeHouseholdProvider);
    final config = ref.watch(appConfigProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: VivSize.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                VivSpacing.screenGutter,
                VivSpacing.sm,
                VivSpacing.screenGutter,
                VivSpacing.xxl,
              ),
              children: [
                VivSectionHeader(title: l10n.moreAppearance),
                const SizedBox(height: VivSpacing.sm),
                VivSegmentedControl<ThemeMode>(
                  selected: themeMode,
                  onChanged: ref.read(themeModeProvider.notifier).set,
                  options: [
                    VivOption(
                      value: ThemeMode.light,
                      label: l10n.themeLight,
                      icon: LucideIcons.sun,
                    ),
                    VivOption(
                      value: ThemeMode.dark,
                      label: l10n.themeDark,
                      icon: LucideIcons.moon,
                    ),
                    VivOption(
                      value: ThemeMode.system,
                      label: l10n.themeSystem,
                      icon: LucideIcons.sunMoon,
                    ),
                  ],
                ),
                const SizedBox(height: VivSpacing.xl),
                VivSectionHeader(title: l10n.settingsGeneralSection),
                const SizedBox(height: VivSpacing.sm),
                VivCard(
                  padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
                  child: Column(
                    children: [
                      VivListTile(
                        icon: LucideIcons.bell,
                        title: l10n.notificationsTitle,
                        subtitle: l10n.settingsNotificationsSubtitle,
                        showChevron: true,
                        onTap: () => context.push(AppRoutes.notifications),
                      ),
                      VivListTile(
                        icon: LucideIcons.workflow,
                        title: l10n.automationsTitle,
                        subtitle: l10n.automationsSubtitle,
                        showChevron: true,
                        onTap: () => context.push(AppRoutes.automations),
                      ),
                    ],
                  ),
                ),
                if (household != null) ...[
                  const SizedBox(height: VivSpacing.xl),
                  VivSectionHeader(title: l10n.settingsHouseholdSection),
                  const SizedBox(height: VivSpacing.sm),
                  VivCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: VivSpacing.xs,
                    ),
                    child: VivListTile(
                      icon: LucideIcons.users,
                      title: household.name.isEmpty
                          ? l10n.demoHouseholdName
                          : household.name,
                      subtitle:
                          '${household.currencyCode} · ${household.timeZone.replaceAll('_', ' ')}',
                      showChevron: true,
                      onTap: () => context.push(AppRoutes.family),
                    ),
                  ),
                ],
                const SizedBox(height: VivSpacing.xl),
                VivSectionHeader(title: l10n.settingsAboutSection),
                const SizedBox(height: VivSpacing.sm),
                VivCard(
                  padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
                  child: Column(
                    children: [
                      VivListTile(
                        icon: LucideIcons.info,
                        title: l10n.settingsVersionLabel,
                        subtitle: '0.1.0 · com.vivensia.app',
                      ),
                      VivListTile(
                        icon: config.hasBackend
                            ? LucideIcons.cloud
                            : LucideIcons.smartphone,
                        title: config.hasBackend
                            ? l10n.settingsBackendConnected
                            : l10n.settingsBackendDemo,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
