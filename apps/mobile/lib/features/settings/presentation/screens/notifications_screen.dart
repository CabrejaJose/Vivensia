import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/settings_providers.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/repositories/settings_repository.dart';

enum _QuietPreset { off, from22to8, from23to7 }

/// Preferencias de notificaciones (preparado para conectar servicio push).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  _QuietPreset _presetOf(NotificationPreferences p) {
    if (!p.hasQuietHours) return _QuietPreset.off;
    if (p.quietHoursStart == 23 && p.quietHoursEnd == 7) {
      return _QuietPreset.from23to7;
    }
    return _QuietPreset.from22to8;
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    NotificationPreferences next,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(settingsActionsProvider).saveNotifications(next);
    } on SettingsFailure {
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsError)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefsAsync = ref.watch(notificationPreferencesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: SafeArea(
        child: switch (prefsAsync) {
          AsyncData(:final value) => Center(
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
                  VivNotice(
                    message: l10n.notificationsPushNotice,
                    tone: VivNoticeTone.info,
                  ),
                  const SizedBox(height: VivSpacing.xl),
                  VivSectionHeader(title: l10n.notificationsCategoriesSection),
                  const SizedBox(height: VivSpacing.sm),
                  VivCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: VivSpacing.xs,
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: const Icon(LucideIcons.sprayCan),
                          title: Text(l10n.notifCleaning),
                          value: value.cleaningReminders,
                          onChanged: (v) => _save(
                            context,
                            ref,
                            value.copyWith(cleaningReminders: v),
                          ),
                        ),
                        SwitchListTile(
                          secondary: const Icon(LucideIcons.calendarDays),
                          title: Text(l10n.notifCalendar),
                          value: value.calendarReminders,
                          onChanged: (v) => _save(
                            context,
                            ref,
                            value.copyWith(calendarReminders: v),
                          ),
                        ),
                        SwitchListTile(
                          secondary: const Icon(LucideIcons.package),
                          title: Text(l10n.notifPantry),
                          value: value.pantryExpiryAlerts,
                          onChanged: (v) => _save(
                            context,
                            ref,
                            value.copyWith(pantryExpiryAlerts: v),
                          ),
                        ),
                        SwitchListTile(
                          secondary: const Icon(LucideIcons.wrench),
                          title: Text(l10n.notifMaintenance),
                          value: value.maintenanceReminders,
                          onChanged: (v) => _save(
                            context,
                            ref,
                            value.copyWith(maintenanceReminders: v),
                          ),
                        ),
                        SwitchListTile(
                          secondary: const Icon(LucideIcons.fileText),
                          title: Text(l10n.notifDocuments),
                          value: value.documentExpiryAlerts,
                          onChanged: (v) => _save(
                            context,
                            ref,
                            value.copyWith(documentExpiryAlerts: v),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: VivSpacing.xl),
                  VivSectionHeader(title: l10n.quietHoursSection),
                  const SizedBox(height: VivSpacing.sm),
                  VivChoiceChips<_QuietPreset>(
                    selected: _presetOf(value),
                    onSelected: (preset) {
                      final next = switch (preset) {
                        _QuietPreset.off => value.copyWith(
                          clearQuietHours: true,
                        ),
                        _QuietPreset.from22to8 => value.copyWith(
                          quietHoursStart: 22,
                          quietHoursEnd: 8,
                        ),
                        _QuietPreset.from23to7 => value.copyWith(
                          quietHoursStart: 23,
                          quietHoursEnd: 7,
                        ),
                      };
                      _save(context, ref, next);
                    },
                    options: [
                      VivOption(
                        value: _QuietPreset.off,
                        label: l10n.quietHoursOff,
                        icon: LucideIcons.bellRing,
                      ),
                      VivOption(
                        value: _QuietPreset.from22to8,
                        label: l10n.quietHoursPreset22,
                        icon: LucideIcons.moon,
                      ),
                      VivOption(
                        value: _QuietPreset.from23to7,
                        label: l10n.quietHoursPreset23,
                        icon: LucideIcons.moon,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(notificationPreferencesProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }
}
