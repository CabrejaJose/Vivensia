import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';

/// Valores sugeridos por el dispositivo para crear un hogar. Se resuelven en
/// `bootstrap()`; el usuario siempre puede cambiarlos.
class DeviceDefaults {
  const DeviceDefaults({this.timeZone = 'UTC', this.currencyCode = 'USD'});

  /// Zona horaria IANA (p. ej. `America/Santo_Domingo`).
  final String timeZone;

  /// Moneda ISO 4217 asociada a la región del dispositivo.
  final String currencyCode;
}

final deviceDefaultsProvider = Provider<DeviceDefaults>(
  (ref) => const DeviceDefaults(),
);

/// Obtiene zona horaria y moneda sugeridas del dispositivo. Nunca falla:
/// ante cualquier error usa los valores por defecto.
Future<DeviceDefaults> resolveDeviceDefaults() async {
  var timeZone = 'UTC';
  var currency = 'USD';
  try {
    timeZone = (await FlutterTimezone.getLocalTimezone()).identifier;
  } catch (_) {}
  try {
    final locale = PlatformDispatcher.instance.locale;
    if (locale.countryCode != null) {
      final name = NumberFormat.simpleCurrency(
        locale: '${locale.languageCode}_${locale.countryCode}',
      ).currencyName;
      if (name != null && RegExp(r'^[A-Z]{3}$').hasMatch(name)) currency = name;
    }
  } catch (_) {}
  return DeviceDefaults(timeZone: timeZone, currencyCode: currency);
}
