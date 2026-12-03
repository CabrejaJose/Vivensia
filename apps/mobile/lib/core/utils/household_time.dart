import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Convierte instantes (UTC) a la hora de pared de la zona horaria del hogar
/// y viceversa. Si la zona no existe se usa UTC.
class HouseholdTime {
  HouseholdTime(this.zone) : _location = _resolve(zone);

  final String zone;
  final tz.Location _location;

  static bool _initialized = false;

  static tz.Location _resolve(String zone) {
    if (!_initialized) {
      tzdata.initializeTimeZones();
      _initialized = true;
    }
    try {
      return tz.getLocation(zone);
    } on Object {
      return tz.UTC;
    }
  }

  /// Hora de pared (sin zona) en el hogar para un instante.
  DateTime toLocal(DateTime instant) {
    final t = tz.TZDateTime.from(instant, _location);
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
  }

  /// Instante UTC de una hora de pared del hogar.
  DateTime toUtc(DateTime wall) => tz.TZDateTime(
    _location,
    wall.year,
    wall.month,
    wall.day,
    wall.hour,
    wall.minute,
  ).toUtc();

  /// Fecha de hoy en el hogar.
  DateTime today(DateTime now) {
    final l = toLocal(now);
    return DateTime(l.year, l.month, l.day);
  }
}
