# Fase 14 · Automatizaciones (Conexión entre módulos)

Estado: **EN REVISIÓN** (2026-12-03)

## Alcance entregado

### Base de datos (`20261203240000_automations.sql`)
- `household_automation_rules`: configuración por hogar de las 4 conexiones entre módulos (`cleaning_to_points`, `maintenance_to_points`, `maintenance_to_calendar`, `pantry_low_to_shopping`).
- `automation_runs`: historial reciente de ejecuciones automáticas con `source_ref_id` y `target_ref_id` para transparencia y reversión al deshacer. `triggered_by` sellado por trigger (`auth.uid()`).
- RLS en ambas tablas (integrantes del hogar; borrar un registro solo el autor u `owner`/`admin`).
- `supabase/tests/database/15_automations_test.sql`: aislamiento por hogar, claves válidas y permisos.

### Contratos e integraciones (`ADR 0009`)
- Contrato puro `AutomationDispatcher` en `lib/core/contracts/automation_dispatcher.dart`.
- Puente en `lib/app/integrations/automation_bridge.dart` sin acoplar los features entre sí:
  - **Limpieza → Puntos**: completar una tarea otorga `effort * 10` puntos (10–30 pts) en Gamificación; deshacer el completado revierte automáticamente los puntos otorgados.
  - **Mantenimiento → Puntos**: registrar una revisión completada otorga 20 puntos; borrar el registro los revierte.
  - **Mantenimiento → Agenda**: crear una nueva revisión programa su fecha en la Agenda del hogar.
  - **Despensa baja → Compras**: reposición bajo demanda hacia la lista activa mediante `ShoppingListSink`.
- Pantalla `AutomationsScreen` (`/automations`, accesible desde Configuración) para activar/pausar cada regla, ejecutar la reposición de despensa y consultar la actividad automática reciente.

## Pruebas
- SQL: las **15 suites** de `supabase/tests/database/` en verde sobre PostgreSQL 18.3 (160 aserciones).
- Flutter: pruebas unitarias (`automations_rules_test.dart`), pruebas entre módulos (`automations_flow_test.dart`) y `layout_test.dart` en verde. `flutter analyze` sin incidencias.
