# Hoja de ruta

Una fase solo se marca como terminada tras superar sus pruebas y recibir aprobación.

| Fase | Nombre | Alcance | Estado |
|---|---|---|---|
| 00 | Fundación técnica | Entorno, repositorio, arquitectura, documentación | COMPLETADO (Sprint 01, aprobado 2026-11-24) |
| 01 | Sistema de diseño | Tokens, temas, componentes, navegación, pantallas base | PENDIENTE |
| 02 | Autenticación | Registro, login, recuperación, perfiles | EN PROGRESO ([detalle](../sprints/phase-02-auth.md)) |
| 03 | Hogares | Creación, integrantes, invitaciones, roles y permisos | EN REVISIÓN ([detalle](../sprints/phase-03-households.md)) |
| 04 | Inicio | Dashboard personalizado | EN REVISIÓN ([detalle](../sprints/phase-04-dashboard.md)) |
| 05 | Limpieza | Habitaciones, tareas, frecuencias, responsables | EN REVISIÓN ([detalle](../sprints/phase-05-cleaning.md)) |
| 06 | Compras | Listas colaborativas en tiempo real | EN REVISIÓN ([detalle](../sprints/phase-06-shopping.md)) |
| 07 | Finanzas | Ingresos, gastos, presupuestos, cuentas compartidas | EN REVISIÓN ([detalle](../sprints/phase-07-finances.md)) |
| 08 | Calendario | Eventos, recordatorios, calendarios familiares | EN REVISIÓN ([detalle](../sprints/phase-08-calendar.md)) |
| 09 | Recetas y menús | Recetario, ingredientes, plan semanal | EN REVISIÓN ([detalle](../sprints/phase-09-10-recipes-pantry.md)) |
| 10 | Despensa | Inventario, cantidades, caducidad, movimientos | EN REVISIÓN ([detalle](../sprints/phase-09-10-recipes-pantry.md)) |
| 11 | Mantenimiento | Activos, revisiones, garantías | EN REVISIÓN ([detalle](../sprints/phase-11-maintenance.md)) |
| 12 | Documentos | Almacenamiento privado/compartido (requiere modelo de amenazas) | EN REVISIÓN ([detalle](../sprints/phase-12-documents.md)) |
| 13 | Gamificación | Puntos, logros, mascota, carga doméstica | EN REVISIÓN ([detalle](../sprints/phase-13-gamification.md)) |
| 14 | Automatizaciones | Conexión entre módulos | EN REVISIÓN ([detalle](../sprints/phase-14-automations.md)) |
| 15 | IA | Asistente, voz, OCR, sugerencias | EN REVISIÓN ([detalle](../sprints/phase-15-settings-assistant.md)) |
| 16 | Monetización | Planes, suscripciones, entitlements | PENDIENTE |
| 17 | Optimización | Offline avanzado, rendimiento, seguridad, accesibilidad | PENDIENTE |
| 18 | Beta | Pruebas con usuarios y dispositivos reales | PENDIENTE |
| 19 | Publicación | App Store, Google Play, lanzamiento | PENDIENTE |

## Modo de ejecución (decisión del responsable, 2026-12-03)

Las funciones que mostraban "Próximamente" se generan **en orden y sin pausas de aprobación
entre ellas**, cada una completa (migraciones + RLS + pruebas SQL, dominio, datos, aplicación,
pantallas y pruebas), con un reporte breve por función. Orden: Hogares (03) → Limpieza (05) →
Compras (06) → Finanzas (07) → Calendario (08) → Recetas y menús (09) → Despensa (10) →
Mantenimiento (11) → Documentos (12) → Gamificación / Mi familia (13) → Configuración y
notificaciones → Asistente (15). IA, push y almacenamiento de documentos se construyen
**preparados para conectar** los servicios externos cuando existan las cuentas y claves.

Nota: el Sprint 01 cubre la Fase 00 y adelanta la base de la Fase 01
(tokens, temas y navegación) para tener una app ejecutable.
