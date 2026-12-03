import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/cleaning_providers.dart';
import '../../domain/cleaning_status.dart';
import '../../domain/entities/cleaning.dart';
import '../cleaning_messages.dart';
import '../widgets/cleaning_forms.dart';
import '../widgets/cleaning_task_tile.dart';

/// Pestaña Tareas: limpieza del hogar activo.
class CleaningScreen extends ConsumerWidget {
  const CleaningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(cleaningDataProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cleaningTitle),
        actions: [
          IconButton(
            tooltip: l10n.cleaningHistory,
            icon: const Icon(LucideIcons.history),
            onPressed: () => context.push(AppRoutes.cleaningHistory),
          ),
        ],
      ),
      floatingActionButton: switch (data) {
        AsyncData(value: final CleaningData d) => FloatingActionButton.extended(
          onPressed: () => _addMenu(context, ref, d),
          icon: const Icon(LucideIcons.plus),
          label: Text(l10n.add),
        ),
        _ => null,
      },
      body: SafeArea(
        child: switch (data) {
          AsyncData(value: final CleaningData d) when d.rooms.isEmpty =>
            VivEmptyState(
              icon: LucideIcons.sparkles,
              title: l10n.cleaningEmptyTitle,
              message: l10n.cleaningEmptyMessage,
              actionLabel: l10n.addRoom,
              onAction: () => showRoomForm(context, ref),
            ),
          AsyncData(value: final CleaningData d) => _CleaningContent(data: d),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(cleaningDataProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }

  static Future<void> _addMenu(
    BuildContext context,
    WidgetRef ref,
    CleaningData data,
  ) {
    final l10n = AppLocalizations.of(context);
    return showVivBottomSheet<void>(
      context,
      title: l10n.add,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (data.rooms.isNotEmpty)
            VivListTile(
              icon: LucideIcons.sparkles,
              title: l10n.addTask,
              onTap: () {
                Navigator.of(sheet).pop();
                showTaskForm(context, ref, rooms: data.rooms);
              },
            ),
          VivListTile(
            icon: LucideIcons.housePlus,
            title: l10n.addRoom,
            onTap: () {
              Navigator.of(sheet).pop();
              showRoomForm(context, ref);
            },
          ),
        ],
      ),
    );
  }
}

class _CleaningContent extends ConsumerWidget {
  const _CleaningContent({required this.data});

  final CleaningData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final now = ref.watch(clockProvider)();
    final members = ref.watch(activeMembersProvider);
    final myId = ref.watch(householdRepositoryProvider).currentUserId;
    final myName = ref.watch(myProfileProvider).value?.displayName;
    final sorted = byUrgency(data.tasks, now);
    final due = sorted
        .where((t) => cleaningStateOf(t, now).needsAttention)
        .toList();
    final upcoming = sorted
        .where((t) => !cleaningStateOf(t, now).needsAttention)
        .toList();
    final percent = (cleanlinessOf(data.tasks, now) * 100).round();

    Widget tile(CleaningTask t) => CleaningTaskTile(
      task: t,
      state: cleaningStateOf(t, now),
      roomName: data.roomOf(t)?.name,
      assigneeName: l10n.memberName(
        members.where((m) => m.userId == t.assigneeId).firstOrNull,
        myId: myId,
        myName: myName,
      ),
      onComplete: () => completeWithUndo(context, ref, t),
      onTap: () => showTaskForm(context, ref, rooms: data.rooms, task: t),
    );

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(top: VivSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VivSectionHeader(title: title),
          const SizedBox(height: VivSpacing.sm),
          child,
        ],
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: VivSize.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            VivSpacing.screenGutter,
            0,
            VivSpacing.screenGutter,
            96,
          ),
          children: [
            VivCard(
              tone: VivCardTone.tonal,
              child: VivProgressBar(
                value: percent / 100,
                label: l10n.cleaningSummaryTitle,
                valueLabel: l10n.cleaningPercent(percent),
              ),
            ),
            section(
              l10n.cleaningDueToday,
              due.isEmpty
                  ? VivNotice(
                      message: l10n.cleaningAllDone,
                      tone: VivNoticeTone.success,
                    )
                  : VivCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: VivSpacing.xs,
                      ),
                      child: Column(children: [for (final t in due) tile(t)]),
                    ),
            ),
            if (upcoming.isNotEmpty)
              section(
                l10n.cleaningUpcoming,
                VivCard(
                  padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
                  child: Column(children: [for (final t in upcoming) tile(t)]),
                ),
              ),
            section(
              l10n.cleaningRooms,
              Column(
                spacing: VivSpacing.md,
                children: [
                  for (final room in data.rooms)
                    VivCard(
                      onTap: () =>
                          context.push(AppRoutes.cleaningRoom(room.id)),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: VivRadius.mdAll,
                            ),
                            child: Icon(
                              roomIcon(room.icon),
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: VivSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(room.name, style: text.titleSmall),
                                const SizedBox(height: VivSpacing.xs),
                                LinearProgressIndicator(
                                  value: cleanlinessOf(
                                    data.tasksIn(room.id),
                                    now,
                                  ),
                                ),
                                const SizedBox(height: VivSpacing.xs),
                                Text(
                                  l10n.roomTaskCount(
                                    data.tasksIn(room.id).length,
                                  ),
                                  style: text.bodySmall?.copyWith(
                                    color: context.vivColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: VivSpacing.sm),
                          Icon(
                            LucideIcons.chevronRight,
                            color: context.vivColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
