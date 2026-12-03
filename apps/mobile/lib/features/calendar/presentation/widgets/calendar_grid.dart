import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../calendar_messages.dart';

/// Cuadrícula de días (una fila por semana, de lunes a domingo).
class CalendarGrid extends StatelessWidget {
  const CalendarGrid({
    required this.days,
    required this.selected,
    required this.today,
    required this.counts,
    required this.onSelect,
    super.key,
    this.month,
  });

  final List<DateTime> days;
  final DateTime selected;
  final DateTime today;
  final Map<DateTime, int> counts;
  final ValueChanged<DateTime> onSelect;

  /// En la vista de mes, los días de otros meses se atenúan.
  final DateTime? month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viv = context.vivColors;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final d in days.take(7))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: VivSpacing.xs),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l10n.weekdayInitial(d),
                        style: text.labelSmall?.copyWith(
                          color: viv.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (var row = 0; row < days.length ~/ 7; row++)
          Row(
            children: [
              for (final d in days.skip(row * 7).take(7))
                Expanded(
                  child: _DayCell(
                    day: d,
                    count: counts[d] ?? 0,
                    isSelected: d == selected,
                    isToday: d == today,
                    isOutside: month != null && d.month != month!.month,
                    onTap: () => onSelect(d),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.count,
    required this.isSelected,
    required this.isToday,
    required this.isOutside,
    required this.onTap,
  });

  final DateTime day;
  final int count;
  final bool isSelected;
  final bool isToday;
  final bool isOutside;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final text = Theme.of(context).textTheme;
    final foreground = isSelected
        ? scheme.onPrimary
        : isOutside
        ? viv.textSecondary
        : viv.textPrimary;
    return Semantics(
      button: true,
      selected: isSelected,
      label: l10n.daySemantics(
        l10n.calendarDayTitle(day),
        l10n.eventCount(count),
      ),
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: VivSize.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.all(VivSpacing.xs / 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: VivSize.calendarDay,
                    height: VivSize.calendarDay,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? scheme.primary : null,
                      border: isToday && !isSelected
                          ? Border.all(
                              color: scheme.primary,
                              width: VivSize.borderFocus,
                            )
                          : null,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(VivSpacing.xs),
                        child: Text(
                          '${day.day}',
                          style: text.bodyMedium?.copyWith(
                            color: foreground,
                            fontWeight: isToday || isSelected
                                ? FontWeight.w700
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: VivSpacing.xs / 2),
                  Container(
                    width: VivSize.dot,
                    height: VivSize.dot,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: count > 0 ? scheme.primary : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
