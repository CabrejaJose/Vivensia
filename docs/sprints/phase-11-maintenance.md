# Fase 11 · Mantenimiento

Estado: **EN REVISIÓN** (modo continuo, 2026-12-03)

## Alcance entregado

### Base de datos (`20261203200000_maintenance.sql`)
- `home_assets`: equipos/bienes del hogar con categoría (`appliance`, `vehicle`, `electronics`, `home`, `other`), marca, modelo, compra y garantía (`warranty_until >= purchased_on`).
- `maintenance_tasks`: revisiones periódicas (1–120 meses) o únicas, opcionalmente ligadas a un equipo con FK compuesta `(asset_id, household_id)` con borrado en cascada; `last_done_on` protegido (solo lo mantiene el servidor por trigger).
- `maintenance_logs`: historial de revisiones con coste exacto `numeric(12, 2) >= 0`, nota y autoría sellada por trigger (`done_by = auth.uid()`). Insertar o borrar un registro recalcula `last_done_on` automáticamente.
- RLS en todas las tablas (miembros del hogar; deshacer un registro solo el autor o `owner`/`admin`), privilegios mínimos y `update` por columnas.
- `supabase/tests/database/11_maintenance_test.sql`: 24 aserciones (acceso cruzado, FK entre hogares, integridad de fechas, coste exacto, triggers de historial y deshacer).

### App
- Dominio: cálculo de próxima fecha (`addMonths` con ajuste a fin de mes), estado (`overdue` / `dueSoon` ≤ 14 días / `upcoming` / `done`), ordenación por vencimiento, estado de garantía (`active` / `expiringSoon` ≤ 30 días / `expired`) y gasto total en céntimos (`Money`).
- Datos: repositorio Supabase + repositorio en memoria con datos de demostración.
- Pantallas: Mantenimiento con vista de Revisiones (aviso de atención, registro rápido, detalle) y Equipos (categorías y estado de garantía), detalle de revisión con historial, gasto total en la moneda del hogar y deshacer.
- `AppModule.maintenance` deja de ser "Próximamente".

## Pruebas
- SQL: las 11 suites de `supabase/tests/database/` en verde sobre PostgreSQL 18.3 (incluidas 24 aserciones nuevas en `11_maintenance_test.sql`).
- Flutter: 322 pruebas en verde (`flutter test`: reglas de mantenimiento, flujos de equipos/revisiones/historial/deshacer, desbordamiento en 4 tamaños × 2 temas hasta texto 2×). `flutter analyze` sin incidencias.

## Pendiente / fuera de alcance
- Recordatorios push antes de vencimientos y garantías (fase de notificaciones).
- Adjuntar facturas/garantías en PDF o foto (se conectará con Fase 12 · Documentos).
