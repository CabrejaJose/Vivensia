# ADR 0008 — Horas del calendario en la zona horaria del hogar

- **Estado:** Aceptado
- **Fecha:** 2026-12-03

## Decisión
- Los eventos se guardan como **instantes UTC** (`timestamptz`) y se muestran en la **zona
  horaria del hogar** (`households.time_zone`, IANA), no en la del teléfono: un hogar repartido
  entre países ve la misma agenda.
- Conversión con el paquete `timezone` (Dart puro, base de datos IANA embebida) encapsulada en
  `core/utils/household_time.dart`. Zona desconocida → UTC.
- **Recurrencia simple** (diaria, semanal, mensual, anual, con fecha de fin opcional) expandida
  en el dominio sobre la **hora de pared**: una clase semanal a las 17:00 sigue a las 17:00 tras
  el cambio de horario. Mensual/anual ajustan al último día del mes (31 → 28/29/30).
- Editar o eliminar un evento recurrente afecta a **toda la serie** (sin excepciones por
  aparición en esta fase).
- **Recordatorios preparados**: `reminder_minutes` por evento y la función
  `private.due_event_reminders` (solo `service_role`) para la futura Edge Function de push
  (Fase 14). Sin servicio de push no se envía nada y la app lo indica.

## Consecuencias
- El dominio no depende de Flutter ni del paquete de zonas: recibe una función de conversión.
- Excepciones por aparición ("solo este evento") requerirán una tabla de excepciones.
- La Edge Function deberá expandir recurrencias para recordatorios de series.
