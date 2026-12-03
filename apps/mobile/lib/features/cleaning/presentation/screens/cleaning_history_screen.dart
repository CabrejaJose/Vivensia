import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/cleaning_providers.dart';
import '../cleaning_messages.dart';

/// Historial de tareas completadas del hogar activo.
class CleaningHistoryScreen extends ConsumerWidget {
  const CleaningHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(cleaningHistoryProvider);
    final tasks = ref.watch(cleaningDataProvider).value?.tasks ?? const [];
    final members = ref.watch(activeMembersProvider);
    final myId = ref.watch(householdRepositoryProvider).currentUserId;
    final myName = ref.watch(myProfileProvider).value?.displayName;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.cleaningHistory)),
      body: SafeArea(
        child: switch (history) {
          AsyncData(:final value) when value.isEmpty => VivEmptyState(
            icon: LucideIcons.history,
            title: l10n.historyEmpty,
          ),
          AsyncData(:final value) => ListView(
            padding: const EdgeInsets.all(VivSpacing.screenGutter),
            children: [
              VivCard(
                padding: const EdgeInsets.symmetric(vertical: VivSpacing.sm),
                child: Column(
                  children: [
                    for (final c in value)
                      VivListTile(
                        icon: LucideIcons.circleCheck,
                        title:
                            tasks
                                .where((t) => t.id == c.taskId)
                                .firstOrNull
                                ?.name ??
                            '—',
                        subtitle: l10n.completedBy(
                          l10n.memberName(
                            members
                                .where((m) => m.userId == c.completedBy)
                                .firstOrNull,
                            myId: myId,
                            myName: myName,
                          ),
                          l10n.dateTime(c.completedAt),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(cleaningHistoryProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }
}
