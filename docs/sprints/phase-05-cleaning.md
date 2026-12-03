# Fase 05 — Limpieza

**Estado:** EN REVISIÓN (modo continuo, 2026-12-03)

## Alcance entregado
- **Backend** (`20261203150000_cleaning.sql`): `rooms`, `cleaning_tasks` (frecuencia 1–365 días,
  esfuerzo 1–3, responsable, rotación, última limpieza) y `task_completions` (id generado en el
  cliente → idempotente). Claves foráneas compuestas impiden mezclar hogares; el responsable debe
  ser integrante. Triggers: completar actualiza la última limpieza y **rota el responsable de forma
  circular**; deshacer recalcula. RLS: cualquier integrante gestiona la limpieza de su hogar; solo
  se completa en nombre propio; se deshace lo propio (o owner/admin).
- **Dominio**: indicador de necesidad (`fresh` < 0,5 · `soon` < 1 · `due` < 1,5 · `overdue`,
  según tiempo transcurrido / frecuencia), limpieza media y orden por urgencia.
- **App**: pestaña **Tareas** real (resumen del hogar, "Para hoy", "Próximas", habitaciones),
  detalle de habitación, formularios de habitación y tarea (frecuencia, esfuerzo, responsable,
  rotación), completar con **deshacer** e historial con quién y cuándo.
- Repositorios Supabase y en memoria (modo demo con 4 habitaciones y 6 tareas de ejemplo).

## Correcciones del sistema de diseño encontradas en esta fase
- `VivProgressBar` desbordaba con texto al 200 %: ahora etiqueta y valor se reparten con `Wrap`
  (prueba de regresión añadida).
- Botón flotante con estilo Vivensia (plano, radio 16).

## Validación
- BD: 109 aserciones (22 nuevas). Flutter: 239/239. Capturas: 30.
