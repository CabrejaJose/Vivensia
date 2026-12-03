import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../../households/domain/entities/household.dart';
import '../domain/entities/calendar_event.dart';

IconData eventCategoryIcon(EventCategory c) => switch (c) {
  EventCategory.family => LucideIcons.heart,
  EventCategory.school => LucideIcons.graduationCap,
  EventCategory.health => LucideIcons.stethoscope,
  EventCategory.work => LucideIcons.briefcase,
  EventCategory.home => LucideIcons.house,
  EventCategory.social => LucideIcons.partyPopper,
  EventCategory.other => LucideIcons.calendar,
};

VivBadgeTone eventCategoryTone(EventCategory c) => switch (c) {
  EventCategory.family => VivBadgeTone.primary,
  EventCategory.school => VivBadgeTone.info,
  EventCategory.health => VivBadgeTone.success,
  EventCategory.work => VivBadgeTone.neutral,
  EventCategory.home => VivBadgeTone.gold,
  EventCategory.social => VivBadgeTone.warning,
  EventCategory.other => VivBadgeTone.neutral,
};

/// Opciones de recordatorio (minutos antes; `null` = sin recordatorio).
const reminderOptions = <int?>[null, 0, 15, 60, 1440];

extension CalendarMessages on AppLocalizations {
  String eventCategory(EventCategory c) => switch (c) {
    EventCategory.family => eventCatFamily,
    EventCategory.school => eventCatSchool,
    EventCategory.health => eventCatHealth,
    EventCategory.work => eventCatWork,
    EventCategory.home => eventCatHome,
    EventCategory.social => eventCatSocial,
    EventCategory.other => eventCatOther,
  };

  String recurrence(Recurrence r) => switch (r) {
    Recurrence.none => recurNone,
    Recurrence.daily => recurDaily,
    Recurrence.weekly => recurWeekly,
    Recurrence.monthly => recurMonthly,
    Recurrence.yearly => recurYearly,
  };

  String reminder(int? minutes) => switch (minutes) {
    null => reminderNone,
    0 => reminderAtTime,
    15 => reminder15m,
    60 => reminder1h,
    _ => reminder1d,
  };

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String calendarMonth(DateTime d) =>
      _cap(DateFormat.yMMMM(localeName).format(d));
  String calendarDayTitle(DateTime d) =>
      _cap(DateFormat.MMMMEEEEd(localeName).format(d));
  String calendarShortDay(DateTime d) => DateFormat.MMMEd(localeName).format(d);
  String calendarTime(DateTime d) => DateFormat.jm(localeName).format(d);
  String weekdayInitial(DateTime d) => _cap(DateFormat.E(localeName).format(d));

  String weekRange(DateTime start) {
    final end = start.add(const Duration(days: 6));
    final f = DateFormat.MMMd(localeName);
    return timeRange(f.format(start), f.format(end));
  }

  String attendeeName(
    String userId,
    List<HouseholdMember> members, {
    required String? myId,
    required String? myName,
  }) {
    if (userId == myId) return myName ?? memberYou;
    return members.where((m) => m.userId == userId).firstOrNull?.displayName ??
        memberNoName;
  }
}
