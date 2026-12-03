# Fase 04 · Inicio (Dashboard con datos reales)

Estado: **EN REVISIÓN** (2026-12-03)

## Alcance entregado

### Agregación desacoplada (`home_summary_bridge.dart`)
- Puente en `lib/app/integrations/home_summary_bridge.dart` siguiendo ADR 0009: `features/dashboard` sigue sin importar el resto de features.
- `homeSummaryRepositoryProvider` agrega en tiempo real los datos del hogar activo (tanto en modo demostración como con Supabase):
  - Tareas de limpieza pendientes/atrasadas (`cleaningDueCountProvider` / `cleaningDataProvider`).
  - Productos pendientes de la lista de compras activa.
  - Eventos de hoy en la zona horaria del hogar (`HouseholdTime`).
  - Productos en despensa y número de recetas (`kitchen`).
  - Revisiones de mantenimiento vencidas o próximas (`maintenance`).
  - Alertas de caducidad de documentos (`documents`).
  - Número de integrantes (`households`).
- Respeta la regla de privacidad de `HomeSummary`: solo contadores agregados (sin importes ni datos privados).
- `isDemo` refleja `activeHouseholdProvider?.isDemo` (solo muestra la insignia *"Datos de ejemplo"* en el hogar de demostración).

### UI del panel
- `TodaySummaryCard`: muestra si todo está bajo control o cuántos pendientes hay para hoy entre tareas, eventos y mantenimiento.
- `AssistantCard`: eliminada la insignia obsoleta *"Próximamente"* (el Asistente ya está implementado).

## Pruebas
- `apps/mobile/test/features/dashboard/dashboard_test.dart`: 18 pruebas en verde, incluyendo actualización inmediata en Inicio al completar una tarea y verificación de datos reales sin etiqueta demo.
- `flutter analyze` sin incidencias.
