import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/calendar_providers.dart';
import '../../domain/calendar_rules.dart';
import '../../domain/entities/calendar_event.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../calendar_messages.dart';

void showCalendarError(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(l10n.calendarError)));
}

/// Crear (sin [event]) o editar un evento. En eventos recurrentes se edita
/// toda la serie.
Future<void> showEventForm(
  BuildContext context,
  WidgetRef ref, {
  CalendarEvent? event,
  DateTime? day,
}) {
  final l10n = AppLocalizations.of(context);
  final time = ref.read(householdTimeProvider);
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController(text: event?.title);
  final location = TextEditingController(text: event?.location);
  final notes = TextEditingController(text: event?.notes);

  DateTime start;
  DateTime end;
  if (event != null) {
    start = time.toLocal(event.startsAt);
    end = time.toLocal(event.endsAt);
    if (event.allDay) end = end.subtract(const Duration(days: 1));
  } else {
    final DateTime base = day ?? ref.read(calendarTodayProvider);
    final now = time.toLocal(ref.read(clockProvider)());
    start = DateTime(base.year, base.month, base.day, now.hour + 1);
    end = start.add(const Duration(hours: 1));
  }
  var allDay = event?.allDay ?? false;
  var category = event?.category ?? EventCategory.family;
  var recurrence = event?.recurrence ?? Recurrence.none;
  var reminder = event?.reminderMinutes;
  var attendees = {...?event?.attendeeIds};
  var showEndError = false;

  return showVivBottomSheet<void>(
    context,
    title: event == null ? l10n.addEvent : l10n.editEvent,
    // Consumer: los integrantes pueden terminar de cargarse con la hoja abierta.
    builder: (sheet) => Consumer(
      builder: (context, sheetRef, _) {
        final members = sheetRef.watch(activeMembersProvider);
        final myId = sheetRef.watch(calendarRepositoryProvider).currentUserId;
        final myName = sheetRef.watch(myProfileProvider).value?.displayName;
        return StatefulBuilder(
          builder: (context, setState) {
            String when(DateTime d) => allDay
                ? l10n.calendarShortDay(d)
                : '${l10n.calendarShortDay(d)} · ${l10n.calendarTime(d)}';

            Future<DateTime?> pick(DateTime initial) async {
              final date = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (date == null || !context.mounted) return null;
              if (allDay) return DateTime(date.year, date.month, date.day);
              final t = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(initial),
              );
              final tod = t ?? TimeOfDay.fromDateTime(initial);
              return DateTime(
                date.year,
                date.month,
                date.day,
                tod.hour,
                tod.minute,
              );
            }

            Widget label(String text) => Padding(
              padding: const EdgeInsets.only(
                top: VivSpacing.lg,
                bottom: VivSpacing.sm,
              ),
              child: VivSectionHeader(title: text),
            );

            return SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    VivTextField(
                      label: l10n.eventTitleLabel,
                      controller: title,
                      prefixIcon: eventCategoryIcon(category),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? l10n.errorEventTitle
                          : null,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: allDay,
                      onChanged: (v) => setState(() => allDay = v),
                      title: Text(l10n.allDay),
                    ),
                    VivListTile(
                      icon: LucideIcons.clock,
                      title: l10n.startLabel,
                      subtitle: when(start),
                      showChevron: true,
                      onTap: () async {
                        final picked = await pick(start);
                        if (picked == null) return;
                        setState(() {
                          final duration = end.difference(start);
                          start = picked;
                          end = picked.add(duration);
                        });
                      },
                    ),
                    VivListTile(
                      icon: LucideIcons.clock,
                      title: l10n.endLabel,
                      subtitle: when(end),
                      showChevron: true,
                      onTap: () async {
                        final picked = await pick(end);
                        if (picked != null) setState(() => end = picked);
                      },
                    ),
                    if (showEndError)
                      VivNotice(
                        message: l10n.errorEventEnd,
                        tone: VivNoticeTone.error,
                      ),
                    label(l10n.categoryLabel),
                    VivChoiceChips<EventCategory>(
                      selected: category,
                      onSelected: (v) => setState(() => category = v),
                      options: [
                        for (final c in EventCategory.values)
                          VivOption(
                            value: c,
                            label: l10n.eventCategory(c),
                            icon: eventCategoryIcon(c),
                          ),
                      ],
                    ),
                    if (members.length > 1) ...[
                      label(l10n.attendeesLabel),
                      VivFilterChips<String>(
                        selected: attendees,
                        onChanged: (v) => setState(() => attendees = v),
                        options: [
                          for (final m in members)
                            VivOption(
                              value: m.userId,
                              label: l10n.attendeeName(
                                m.userId,
                                members,
                                myId: myId,
                                myName: myName,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: VivSpacing.xs),
                      Text(
                        l10n.attendeesHint,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: context.vivColors.textSecondary),
                      ),
                    ],
                    label(l10n.recurrenceLabel),
                    VivChoiceChips<Recurrence>(
                      selected: recurrence,
                      onSelected: (v) => setState(() => recurrence = v),
                      options: [
                        for (final r in Recurrence.values)
                          VivOption(value: r, label: l10n.recurrence(r)),
                      ],
                    ),
                    label(l10n.reminderLabel),
                    VivChoiceChips<int?>(
                      selected: reminder,
                      onSelected: (v) => setState(() => reminder = v),
                      options: [
                        for (final m in reminderOptions)
                          VivOption(value: m, label: l10n.reminder(m)),
                      ],
                    ),
                    if (reminder != null) ...[
                      const SizedBox(height: VivSpacing.sm),
                      VivNotice(message: l10n.reminderPreparedHint),
                    ],
                    const SizedBox(height: VivSpacing.lg),
                    VivTextField(
                      label: l10n.locationLabel,
                      controller: location,
                      prefixIcon: LucideIcons.mapPin,
                    ),
                    const SizedBox(height: VivSpacing.lg),
                    VivTextField(
                      label: l10n.noteLabel,
                      controller: notes,
                      maxLines: 3,
                    ),
                    const SizedBox(height: VivSpacing.xl),
                    VivButton(
                      label: l10n.save,
                      expand: true,
                      onPressed: () async {
                        final error = validateEventDraft(
                          title: title.text,
                          start: start,
                          end: end,
                        );
                        final titleOk = formKey.currentState!.validate();
                        setState(
                          () => showEndError =
                              error == EventDraftError.endBeforeStart,
                        );
                        if (!titleOk || error != null) return;
                        final draft = EventDraft(
                          title: title.text,
                          start: start,
                          end: end,
                          allDay: allDay,
                          category: category,
                          recurrence: recurrence,
                          reminderMinutes: reminder,
                          attendeeIds: attendees.toList(),
                          location: location.text,
                          notes: notes.text,
                        );
                        Navigator.of(sheet).pop();
                        try {
                          final actions = ref.read(calendarActionsProvider);
                          if (event == null) {
                            await actions.create(draft);
                          } else {
                            await actions.update(event, draft);
                          }
                        } on CalendarFailure {
                          if (context.mounted) showCalendarError(context);
                        }
                      },
                    ),
                    if (event != null) ...[
                      const SizedBox(height: VivSpacing.sm),
                      VivButton(
                        label: l10n.deleteEvent,
                        variant: VivButtonVariant.destructive,
                        expand: true,
                        onPressed: () async {
                          final ok = await showVivConfirmDialog(
                            context,
                            title: l10n.deleteEventConfirmTitle(event.title),
                            message: event.recurrence == Recurrence.none
                                ? l10n.deleteEventMessage
                                : l10n.deleteEventRecurringMessage,
                            confirmLabel: l10n.delete,
                            cancelLabel: l10n.cancel,
                            destructive: true,
                          );
                          if (!ok) return;
                          if (sheet.mounted) Navigator.of(sheet).pop();
                          try {
                            await ref
                                .read(calendarActionsProvider)
                                .delete(event.id);
                          } on CalendarFailure {
                            if (context.mounted) showCalendarError(context);
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
