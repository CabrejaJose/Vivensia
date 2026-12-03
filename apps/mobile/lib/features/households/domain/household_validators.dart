/// Validaciones de hogar (puras). Coinciden con las restricciones de BD.
enum HouseholdNameError { empty, tooLong }

const int maxHouseholdNameLength = 80;

HouseholdNameError? validateHouseholdName(String value) {
  final v = value.trim();
  if (v.isEmpty) return HouseholdNameError.empty;
  if (v.length > maxHouseholdNameLength) return HouseholdNameError.tooLong;
  return null;
}

final _codePattern = RegExp(r'^[A-HJ-NP-Z2-9]{8}$');

/// Normaliza un código de invitación (mayúsculas, sin espacios ni guiones).
String normalizeInvitationCode(String value) =>
    value.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');

bool isValidInvitationCode(String value) =>
    _codePattern.hasMatch(normalizeInvitationCode(value));

/// Monedas ofrecidas al crear un hogar (ISO 4217). No se fija ninguna en la
/// lógica: es solo una lista de sugerencias.
const suggestedCurrencies = [
  'DOP',
  'USD',
  'EUR',
  'MXN',
  'COP',
  'ARS',
  'CLP',
  'PEN',
  'GTQ',
  'CRC',
  'PAB',
  'UYU',
  'BOB',
  'PYG',
  'HNL',
  'NIO',
  'VES',
  'BRL',
  'CAD',
  'GBP',
];

/// Zonas horarias IANA sugeridas (además de la del dispositivo).
const suggestedTimeZones = [
  'America/Santo_Domingo',
  'America/Puerto_Rico',
  'America/New_York',
  'America/Chicago',
  'America/Denver',
  'America/Los_Angeles',
  'America/Mexico_City',
  'America/Bogota',
  'America/Lima',
  'America/Caracas',
  'America/Santiago',
  'America/Argentina/Buenos_Aires',
  'America/Montevideo',
  'America/Asuncion',
  'America/La_Paz',
  'America/Guatemala',
  'America/Costa_Rica',
  'America/Panama',
  'America/Tegucigalpa',
  'America/Managua',
  'America/El_Salvador',
  'America/Havana',
  'America/Sao_Paulo',
  'America/Toronto',
  'Europe/Madrid',
  'Europe/London',
  'Europe/Paris',
  'Europe/Berlin',
  'Europe/Rome',
  'Europe/Lisbon',
  'UTC',
];
