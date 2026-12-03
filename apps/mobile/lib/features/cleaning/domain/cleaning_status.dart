import 'entities/cleaning.dart';

/// Nivel de necesidad de limpieza de una tarea.
enum CleaningLevel { fresh, soon, due, overdue }

/// Estado calculado de una tarea en un instante.
class CleaningState {
  const CleaningState({
    required this.ratio,
    required this.level,
    required this.dueAt,
  });

  /// Tiempo transcurrido / frecuencia (0 = recién hecha, 1 = toca hoy).
  final double ratio;
  final CleaningLevel level;
  final DateTime dueAt;

  /// Limpieza estimada 0–1 (1 = impecable).
  double get cleanliness => (1 - ratio).clamp(0.0, 1.0);

  bool get needsAttention =>
      level == CleaningLevel.due || level == CleaningLevel.overdue;
}

/// Indicador estimado según la frecuencia: una tarea nunca hecha cuenta
/// desde su creación.
CleaningState cleaningStateOf(CleaningTask task, DateTime now) {
  final since = task.lastCompletedAt ?? task.createdAt;
  final period = Duration(days: task.frequencyDays);
  final elapsed = now.difference(since);
  final ratio = elapsed.isNegative ? 0.0 : elapsed.inMinutes / period.inMinutes;
  final level = ratio < 0.5
      ? CleaningLevel.fresh
      : ratio < 1
      ? CleaningLevel.soon
      : ratio < 1.5
      ? CleaningLevel.due
      : CleaningLevel.overdue;
  return CleaningState(ratio: ratio, level: level, dueAt: since.add(period));
}

/// Limpieza media de un conjunto de tareas (1 si no hay tareas).
double cleanlinessOf(Iterable<CleaningTask> tasks, DateTime now) {
  final list = tasks.toList();
  if (list.isEmpty) return 1;
  final total = list.fold<double>(
    0,
    (sum, t) => sum + cleaningStateOf(t, now).cleanliness,
  );
  return total / list.length;
}

/// Tareas ordenadas por urgencia (más atrasadas primero).
List<CleaningTask> byUrgency(Iterable<CleaningTask> tasks, DateTime now) =>
    tasks.toList()..sort(
      (a, b) => cleaningStateOf(
        b,
        now,
      ).ratio.compareTo(cleaningStateOf(a, now).ratio),
    );

/// Frecuencias sugeridas (días).
const suggestedFrequencies = [1, 3, 7, 14, 30, 90];

enum CleaningNameError { empty, tooLong }

CleaningNameError? validateCleaningName(String value, {int max = 80}) {
  final v = value.trim();
  if (v.isEmpty) return CleaningNameError.empty;
  if (v.length > max) return CleaningNameError.tooLong;
  return null;
}
