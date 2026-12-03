import 'entities/maintenance.dart';

/// Días de antelación para avisar de una revisión próxima.
const maintenanceSoonDays = 14;

/// Días de antelación para avisar de que una garantía termina.
const warrantySoonDays = 30;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Suma meses ajustando al último día del mes (31 ene + 1 mes = 28/29 feb).
DateTime addMonths(DateTime date, int months) {
  final total = date.month - 1 + months;
  final year = date.year + (total ~/ 12);
  final month = total % 12 + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, date.day > lastDay ? lastDay : date.day);
}

/// Próxima fecha de una revisión, o `null` si era única y ya se hizo.
DateTime? nextDueOf(MaintenanceTask task) {
  final last = task.lastDoneOn;
  if (last == null) return _day(task.firstDueOn);
  final interval = task.intervalMonths;
  if (interval == null) return null;
  return addMonths(_day(last), interval);
}

enum MaintenanceStatus { overdue, dueSoon, upcoming, done }

MaintenanceStatus maintenanceStatusOf(MaintenanceTask task, DateTime today) {
  final next = nextDueOf(task);
  if (next == null) return MaintenanceStatus.done;
  final days = next.difference(_day(today)).inDays;
  if (days < 0) return MaintenanceStatus.overdue;
  if (days <= maintenanceSoonDays) return MaintenanceStatus.dueSoon;
  return MaintenanceStatus.upcoming;
}

/// Días hasta la próxima revisión (negativo si está vencida).
int? daysUntilDue(MaintenanceTask task, DateTime today) =>
    nextDueOf(task)?.difference(_day(today)).inDays;

/// Revisiones pendientes ordenadas por fecha; las únicas ya hechas, al final.
List<MaintenanceTask> sortByDue(Iterable<MaintenanceTask> tasks) {
  final list = tasks.toList();
  list.sort((a, b) {
    final da = nextDueOf(a);
    final db = nextDueOf(b);
    if (da == null && db == null) {
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    }
    if (da == null) return 1;
    if (db == null) return -1;
    final c = da.compareTo(db);
    return c != 0 ? c : a.title.toLowerCase().compareTo(b.title.toLowerCase());
  });
  return list;
}

/// Revisiones que necesitan atención (vencidas o próximas).
int attentionCount(Iterable<MaintenanceTask> tasks, DateTime today) => tasks
    .where((t) {
      final s = maintenanceStatusOf(t, today);
      return s == MaintenanceStatus.overdue || s == MaintenanceStatus.dueSoon;
    })
    .length;

enum WarrantyStatus { none, active, expiringSoon, expired }

WarrantyStatus warrantyStatusOf(HomeAsset asset, DateTime today) {
  final until = asset.warrantyUntil;
  if (until == null) return WarrantyStatus.none;
  final days = _day(until).difference(_day(today)).inDays;
  if (days < 0) return WarrantyStatus.expired;
  if (days <= warrantySoonDays) return WarrantyStatus.expiringSoon;
  return WarrantyStatus.active;
}

/// Gasto total registrado en un historial (céntimos, moneda del hogar).
int totalCostCents(Iterable<MaintenanceLog> logs) =>
    logs.fold(0, (sum, l) => sum + (l.costCents ?? 0));
