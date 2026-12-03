import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/cleaning_providers.dart';
import '../../domain/cleaning_status.dart';
import '../../domain/entities/cleaning.dart';
import '../../domain/repositories/cleaning_repository.dart';
import '../cleaning_messages.dart';

void _showError(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(l10n.cleaningError)));
}

/// Crear o editar una habitación.
Future<void> showRoomForm(BuildContext context, WidgetRef ref, {Room? room}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: room?.name);
  var icon = room?.icon ?? 'other';
  return showVivBottomSheet<void>(
    context,
    title: room == null ? l10n.addRoom : l10n.editRoom,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VivTextField(
                label: l10n.roomNameLabel,
                controller: name,
                prefixIcon: roomIcon(icon),
                validator: (v) => l10n.cleaningNameError(
                  validateCleaningName(v ?? '', max: 60),
                ),
              ),
              const SizedBox(height: VivSpacing.lg),
              VivSectionHeader(title: l10n.roomIconLabel),
              const SizedBox(height: VivSpacing.sm),
              VivChoiceChips<String>(
                selected: icon,
                onSelected: (v) {
                  setState(() => icon = v);
                  if (name.text.trim().isEmpty) name.text = l10n.roomType(v);
                },
                options: [
                  for (final key in roomIconKeys)
                    VivOption(
                      value: key,
                      label: l10n.roomType(key),
                      icon: roomIcon(key),
                    ),
                ],
              ),
              const SizedBox(height: VivSpacing.xl),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final actions = ref.read(cleaningActionsProvider);
                  Navigator.of(sheet).pop();
                  try {
                    if (room == null) {
                      await actions.addRoom(name.text, icon: icon);
                    } else {
                      await actions.updateRoom(
                        room.copyWith(name: name.text.trim(), icon: icon),
                      );
                    }
                  } on CleaningFailure {
                    if (context.mounted) _showError(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Crear o editar una tarea.
Future<void> showTaskForm(
  BuildContext context,
  WidgetRef ref, {
  required List<Room> rooms,
  CleaningTask? task,
  String? roomId,
}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: task?.name);
  var room = task?.roomId ?? roomId ?? rooms.first.id;
  var frequency = task?.frequencyDays ?? 7;
  var effort = task?.effort ?? 2;
  var assignee = task?.assigneeId;
  var rotate = task?.rotateAssignee ?? false;
  final members = ref.read(activeMembersProvider);
  final myId = ref.read(householdRepositoryProvider).currentUserId;
  final myName = ref.read(myProfileProvider).value?.displayName;

  return showVivBottomSheet<void>(
    context,
    title: task == null ? l10n.addTask : l10n.editTask,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VivTextField(
                label: l10n.taskNameLabel,
                hint: l10n.taskNameHint,
                controller: name,
                prefixIcon: LucideIcons.sparkles,
                validator: (v) =>
                    l10n.cleaningNameError(validateCleaningName(v ?? '')),
              ),
              const SizedBox(height: VivSpacing.lg),
              VivSectionHeader(title: l10n.taskRoomLabel),
              const SizedBox(height: VivSpacing.sm),
              VivChoiceChips<String>(
                selected: room,
                onSelected: (v) => setState(() => room = v),
                options: [
                  for (final r in rooms)
                    VivOption(
                      value: r.id,
                      label: r.name,
                      icon: roomIcon(r.icon),
                    ),
                ],
              ),
              const SizedBox(height: VivSpacing.lg),
              VivSectionHeader(title: l10n.taskFrequencyLabel),
              const SizedBox(height: VivSpacing.sm),
              VivChoiceChips<int>(
                selected: frequency,
                onSelected: (v) => setState(() => frequency = v),
                options: [
                  for (final d in {...suggestedFrequencies, frequency})
                    VivOption(value: d, label: l10n.frequency(d)),
                ],
              ),
              const SizedBox(height: VivSpacing.lg),
              VivSectionHeader(title: l10n.taskEffortLabel),
              const SizedBox(height: VivSpacing.sm),
              VivSegmentedControl<int>(
                selected: effort,
                onChanged: (v) => setState(() => effort = v),
                options: [
                  for (final e in [1, 2, 3])
                    VivOption(value: e, label: l10n.effort(e)),
                ],
              ),
              const SizedBox(height: VivSpacing.lg),
              VivSectionHeader(title: l10n.taskAssigneeLabel),
              const SizedBox(height: VivSpacing.sm),
              VivChoiceChips<String>(
                selected: assignee ?? '',
                onSelected: (v) =>
                    setState(() => assignee = v.isEmpty ? null : v),
                options: [
                  VivOption(value: '', label: l10n.assigneeNobody),
                  for (final m in members)
                    VivOption(
                      value: m.userId,
                      label: l10n.memberName(m, myId: myId, myName: myName),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: rotate,
                onChanged: (v) => setState(() => rotate = v),
                title: Text(l10n.taskRotateLabel),
                subtitle: Text(l10n.taskRotateHint),
              ),
              const SizedBox(height: VivSpacing.lg),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.of(sheet).pop();
                  try {
                    await ref
                        .read(cleaningActionsProvider)
                        .saveTask(
                          id: task?.id,
                          roomId: room,
                          name: name.text,
                          frequencyDays: frequency,
                          effort: effort,
                          assigneeId: assignee,
                          rotateAssignee: rotate,
                        );
                  } on CleaningFailure {
                    if (context.mounted) _showError(context);
                  }
                },
              ),
              if (task != null) ...[
                const SizedBox(height: VivSpacing.sm),
                VivButton(
                  label: l10n.deleteTask,
                  icon: LucideIcons.trash2,
                  variant: VivButtonVariant.tertiary,
                  expand: true,
                  onPressed: () async {
                    Navigator.of(sheet).pop();
                    try {
                      await ref
                          .read(cleaningActionsProvider)
                          .deleteTask(task.id);
                    } on CleaningFailure {
                      if (context.mounted) _showError(context);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Marca una tarea como hecha y ofrece deshacer.
Future<void> completeWithUndo(
  BuildContext context,
  WidgetRef ref,
  CleaningTask task,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(cleaningActionsProvider);
  try {
    final id = await actions.complete(task);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.taskCompleted(task.name)),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => actions.undo(id),
          ),
        ),
      );
  } on CleaningFailure {
    messenger.showSnackBar(SnackBar(content: Text(l10n.cleaningError)));
  }
}
