import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/calendar_providers.dart';
import '../../domain/calendar_rules.dart';
import '../../domain/entities/calendar_event.dart';
import '../calendar_messages.dart';
import '../widgets/calendar_grid.dart';
import '../widgets/event_form.dart';

/// Pestaña Agenda: calendario familiar del hogar activo.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final events = ref.watch(calendarEventsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendarTitle),
        actions: [
          IconButton(
            tooltip: l10n.calendarToday,
            icon: const Icon(LucideIcons.calendarCheck),
            onPressed: () => ref.read(selectedDayProvider.notifier).today(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Varias pestañas con botón flotante conviven en el IndexedStack.
        heroTag: null,
        onPressed: () =>
            showEventForm(context, ref, day: ref.read(selectedDayProvider)),
        icon: const Icon(LucideIcons.plus),
        label: Text(l10n.addEvent),
      ),
      body: SafeArea(
        child: switch (events) {
          AsyncData(:final value) => _CalendarContent(events: value),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(calendarEventsProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }
}

class _CalendarContent extends ConsumerWidget {
  const _CalendarContent({required this.events});

  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final view = ref.watch(calendarViewProvider);
    final selected = ref.watch(selectedDayProvider);
    final today = ref.watch(calendarTodayProvider);
    final time = ref.watch(householdTimeProvider);
    final selectedNotifier = ref.read(selectedDayProvider.notifier);
    final isMonth = view == CalendarView.month;

    final days = isMonth
        ? monthGrid(selected)
        : [
            for (var i = 0; i < 7; i++)
              startOfWeek(selected).add(Duration(days: i)),
          ];
    final from = days.first;
    final to = DateTime(days.last.year, days.last.month, days.last.day + 1);
    final counts = countByDay(events, from, to, time.toLocal);
    final dayItems = occurrencesOn(events, selected, time.toLocal);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: VivSize.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            VivSpacing.sm,
            0,
            VivSpacing.sm,
            96,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: VivSpacing.sm),
              child: VivSegmentedControl<CalendarView>(
                selected: view,
                onChanged: ref.read(calendarViewProvider.notifier).set,
                options: [
                  VivOption(
                    value: CalendarView.month,
                    label: l10n.calendarMonthView,
                  ),
                  VivOption(
                    value: CalendarView.week,
                    label: l10n.calendarWeekView,
                  ),
                ],
              ),
            ),
            const SizedBox(height: VivSpacing.sm),
            Row(
              children: [
                IconButton(
                  tooltip: isMonth ? l10n.previousMonth : l10n.previousWeek,
                  icon: const Icon(LucideIcons.chevronLeft),
                  onPressed: () => selectedNotifier.shift(-1),
                ),
                Expanded(
                  child: Text(
                    isMonth
                        ? l10n.calendarMonth(selected)
                        : l10n.weekRange(days.first),
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: isMonth ? l10n.nextMonth : l10n.nextWeek,
                  icon: const Icon(LucideIcons.chevronRight),
                  onPressed: () => selectedNotifier.shift(1),
                ),
              ],
            ),
            CalendarGrid(
              days: days,
              selected: selected,
              today: today,
              counts: counts,
              month: isMonth ? selected : null,
              onSelect: selectedNotifier.select,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                VivSpacing.sm,
                VivSpacing.xl,
                VivSpacing.sm,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VivSectionHeader(title: l10n.calendarDayTitle(selected)),
                  const SizedBox(height: VivSpacing.sm),
                  if (dayItems.isEmpty)
                    VivNotice(message: l10n.noEventsDay)
                  else
                    VivCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: VivSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          for (final o in dayItems)
                            _OccurrenceTile(
                              occurrence: o,
                              day: selected,
                              onTap: () =>
                                  showEventForm(context, ref, event: o.event),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: VivSpacing.lg),
                  Text(
                    l10n.timeZoneNote(time.zone),
                    style: text.bodySmall?.copyWith(color: viv.textSecondary),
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

class _OccurrenceTile extends ConsumerWidget {
  const _OccurrenceTile({
    required this.occurrence,
    required this.day,
    required this.onTap,
  });

  final Occurrence occurrence;
  final DateTime day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final e = occurrence.event;
    final members = ref.watch(activeMembersProvider);
    final myId = ref.watch(calendarRepositoryProvider).currentUserId;
    final myName = ref.watch(myProfileProvider).value?.displayName;

    final sameDay =
        dateOnly(occurrence.start) == day && dateOnly(occurrence.end) == day;
    final when = e.allDay
        ? l10n.allDay
        : sameDay
        ? l10n.timeRange(
            l10n.calendarTime(occurrence.start),
            l10n.calendarTime(occurrence.end),
          )
        : l10n.timeRange(
            '${l10n.calendarShortDay(occurrence.start)} ${l10n.calendarTime(occurrence.start)}',
            '${l10n.calendarShortDay(occurrence.end)} ${l10n.calendarTime(occurrence.end)}',
          );
    final who = e.attendeeIds.isEmpty
        ? l10n.everyone
        : e.attendeeIds
              .map(
                (id) =>
                    l10n.attendeeName(id, members, myId: myId, myName: myName),
              )
              .join(', ');
    final details = [?e.location, who].join(' · ');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: VivSpacing.lg,
          vertical: VivSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              child: Icon(
                eventCategoryIcon(e.category),
                size: VivSize.iconMd,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: VivSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: VivSpacing.xs / 2,
                children: [
                  Text(
                    when,
                    style: text.labelLarge?.copyWith(color: scheme.primary),
                  ),
                  Text(e.title, style: text.bodyLarge),
                  Text(
                    details,
                    style: text.bodySmall?.copyWith(color: viv.textSecondary),
                  ),
                  const SizedBox(height: VivSpacing.xs),
                  Wrap(
                    spacing: VivSpacing.sm,
                    runSpacing: VivSpacing.xs,
                    children: [
                      VivBadge(
                        label: l10n.eventCategory(e.category),
                        tone: eventCategoryTone(e.category),
                      ),
                      if (e.recurrence != Recurrence.none)
                        VivBadge(label: l10n.recurrence(e.recurrence)),
                      if (e.reminderMinutes != null)
                        VivBadge(
                          label: l10n.reminder(e.reminderMinutes),
                          icon: LucideIcons.bell,
                        ),
                    ],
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
