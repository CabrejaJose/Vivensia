# Fase 08 — Calendario

**Estado:** EN REVISIÓN (modo continuo, 2026-12-03)

## Alcance entregado
- **Backend** (`20261203180000_calendar.sql`): `calendar_events` (UTC, todo el día, categoría,
  lugar, notas, recurrencia simple con fin, `reminder_minutes`, id del cliente para idempotencia,
  autoría fijada por el servidor) y `calendar_event_attendees` (solo integrantes del hogar, FK
  compuesta). RLS por hogar; columnas actualizables acotadas.
- **Recordatorios preparados para push**: `private.due_event_reminders(desde, hasta)` devuelve
  a quién avisar (asistentes o, si no hay, todo el hogar); solo `service_role` puede usarla.
- **Zona horaria del hogar** (ADR 0008): `HouseholdTime` con el paquete `timezone`.
- **Dominio**: cuadrícula de mes (lunes a domingo), expansión de recurrencias en hora de pared
  (fin de mes y horario de verano), eventos de varios días, conteo por día y validación.
- **App**: pestaña **Agenda** real (sustituye el marcador): vista Mes/Semana con puntos por día,
  "Hoy", lista del día (hora o "Todo el día", lugar, asistentes, categoría, repetición y
  recordatorio), crear/editar/eliminar evento (series completas), nota de zona horaria.
  Componente nuevo `VivFilterChips` (selección múltiple) y tokens `VivSize.calendarDay`/`dot`.
- Día del calendario accesible: botón con etiqueta "Miércoles, 25 de noviembre, 2 eventos".

## Corregido
- La prueba de integración en dispositivo esperaba "Próximamente" en Finanzas (falló el job
  Android del commit `2410885`); ahora comprueba Finanzas real y usa Mantenimiento para
  "Próximamente".

## Pendiente (preparado)
- Envío real de recordatorios (Fase 14, push con FCM/APNs).
- Excepciones por aparición en series ("solo este evento").
- Sincronización con Google Calendar / iCloud (requiere servicios externos).

## Validación
- BD: 170 aserciones (19 nuevas: aislamiento, asistentes, validaciones, recordatorios).
- Flutter: 296/296 (reglas y zonas horarias, 8 flujos, desbordamiento en 4 tamaños × 2 temas).
  Capturas: 40 (2 nuevas, revisadas).
