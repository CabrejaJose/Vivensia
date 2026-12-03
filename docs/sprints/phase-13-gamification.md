# Fase 13 · Gamificación / Mi familia

Estado: **EN REVISIÓN** (modo continuo, 2026-12-03)

## Alcance entregado

### Base de datos (`20261203220000_gamification.sql`)
- `household_companions`: planta colaborativa del hogar (`name`, `weekly_goal` entre 20 y 5000 puntos).
- `household_activity_points`: registro de puntos por origen (`cleaning`, `shopping`, `maintenance`, `cooking`, `manual`), puntos (1–500), fecha y nota opcional.
- Trigger `validate_activity_point`: sella `user_id = auth.uid()` cuando es nulo, valida que el destinatario sea integrante del hogar e impide que un `member` registre puntos en nombre de otra persona.
- RLS en ambas tablas (miembros del hogar; deshacer un registro solo el autor u `owner`/`admin`).
- `supabase/tests/database/13_gamification_test.sql`: aislamiento por hogar, validación de rangos y permisos de registro/borrado.

### App
- Dominio: puntos de la semana actual (lunes a domingo), etapas de la planta del hogar (`seed`, `sprout`, `bloom`, `flourish`), racha consecutiva en días, reparto de carga doméstica entre integrantes (puntos y porcentaje) y logros del hogar (`firstStep`, `weekStreak`, `teamEffort`, `centuryPoints`, `balancedHome`).
- Datos: repositorio Supabase + repositorio en memoria con datos de demostración.
- Pantallas: `GamificationScreen` (`/family/progress`) accesible desde *Mi familia* mediante navegación desacoplada (sin imports entre features), con planta del hogar personalizable, reparto de carga por integrante, logros, actividad reciente y registro de puntos con deshacer.

## Pruebas
- SQL: las 13 suites de `supabase/tests/database/` en verde sobre PostgreSQL 18.3.
- Flutter: **333 pruebas en verde** (`flutter test`: reglas de gamificación, flujos desde *Mi familia*, registro/deshacer, personalización de planta y desbordamiento en 4 tamaños × 2 temas hasta texto 2×). `flutter analyze` sin incidencias.

## Pendiente / fuera de alcance
- Suma automática de puntos al completar tareas de limpieza o mantenimiento (se conectará en Fase 14 · Automatizaciones).
