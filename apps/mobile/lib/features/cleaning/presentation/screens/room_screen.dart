import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/cleaning_providers.dart';
import '../../domain/cleaning_status.dart';
import '../../domain/repositories/cleaning_repository.dart';
import '../cleaning_messages.dart';
import '../widgets/cleaning_forms.dart';
import '../widgets/cleaning_task_tile.dart';

/// Detalle de una habitación: sus tareas y su estado.
class RoomScreen extends ConsumerWidget {
  const RoomScreen({required this.roomId, super.key});

  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(cleaningDataProvider).value;
    final room = data?.rooms.where((r) => r.id == roomId).firstOrNull;
    if (data == null || room == null) {
      return Scaffold(
        appBar: AppBar(),
        body: VivLoadingState(label: l10n.loading),
      );
    }
    final now = ref.watch(clockProvider)();
    final tasks = byUrgency(data.tasksIn(room.id), now);
    final members = ref.watch(activeMembersProvider);
    final myId = ref.watch(householdRepositoryProvider).currentUserId;
    final myName = ref.watch(myProfileProvider).value?.displayName;
    final percent = (cleanlinessOf(tasks, now) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(room.name),
        actions: [
          IconButton(
            tooltip: l10n.editRoom,
            icon: const Icon(LucideIcons.pencil),
            onPressed: () => showRoomForm(context, ref, room: room),
          ),
          IconButton(
            tooltip: l10n.deleteRoom,
            icon: const Icon(LucideIcons.trash2),
            onPressed: () async {
              final ok = await showVivConfirmDialog(
                context,
                title: l10n.deleteRoomConfirmTitle(room.name),
                message: l10n.deleteRoomConfirmMessage,
                confirmLabel: l10n.delete,
                cancelLabel: l10n.cancel,
                destructive: true,
              );
              if (!ok || !context.mounted) return;
              try {
                await ref.read(cleaningActionsProvider).deleteRoom(room.id);
                if (context.mounted) context.pop();
              } on CleaningFailure {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.cleaningError)));
                }
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            showTaskForm(context, ref, rooms: data.rooms, roomId: room.id),
        icon: const Icon(LucideIcons.plus),
        label: Text(l10n.addTask),
      ),
      body: SafeArea(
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
                label: room.name,
                valueLabel: l10n.cleaningPercent(percent),
              ),
            ),
            const SizedBox(height: VivSpacing.lg),
            if (tasks.isEmpty)
              VivNotice(message: l10n.roomTaskCount(0))
            else
              VivCard(
                padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
                child: Column(
                  children: [
                    for (final t in tasks)
                      CleaningTaskTile(
                        task: t,
                        state: cleaningStateOf(t, now),
                        assigneeName: l10n.memberName(
                          members
                              .where((m) => m.userId == t.assigneeId)
                              .firstOrNull,
                          myId: myId,
                          myName: myName,
                        ),
                        onComplete: () => completeWithUndo(context, ref, t),
                        onTap: () => showTaskForm(
                          context,
                          ref,
                          rooms: data.rooms,
                          task: t,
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
