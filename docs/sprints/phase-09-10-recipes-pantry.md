# Fases 09–10 · Recetas, menús y Despensa

Estado: **EN REVISIÓN** (modo continuo, 2026-12-03)

## Alcance entregado

### Base de datos (`20261203190000_kitchen.sql`)
- `recipes`, `recipe_ingredients`, `recipe_steps` (FK compuestas `(id, household_id)`,
  borrado en cascada; `created_by` sellado por trigger).
- `meal_plan_entries`: un hueco único por hogar + fecha + comida (desayuno/almuerzo/cena),
  con receta o texto libre.
- `pantry_items`: cantidad `numeric ≥ 0`, ubicación (despensa/nevera/congelador/otro),
  caducidad y umbral de "quedan pocos".
- RLS en todas las tablas (miembros del hogar), permisos mínimos y `update` por columnas.
- `supabase/tests/database/10_kitchen_test.sql`: 20 aserciones (acceso cruzado incluido).

### App
- Dominio: interpretación de líneas de ingredientes ("250 g harina", "1/2 taza de leche"),
  normalización de nombres (mayúsculas, tildes, plurales), escalado de raciones, ingredientes
  que faltan según la despensa, avisos de caducidad (caducado / ≤ 3 días) y existencias bajas.
- Datos: repositorio Supabase + repositorio en memoria con datos de demostración.
- Pantallas: Recetas (búsqueda, lo que falta), detalle con raciones ajustables, Menú semanal
  (navegación por semanas, hueco con receta o texto libre) y Despensa (agrupada por
  ubicación, ± existencias, avisos).
- Integración con Compras mediante contrato de `core` (ADR 0009): "Añadir lo que falta a la
  compra" (receta y semana) y "Añadir lo que queda poco a la compra".
- `AppModule.recipes` y `AppModule.pantry` dejan de ser "Próximamente".

## Pruebas
- SQL: 190 aserciones en total, todas en verde (`scripts/test-db.sh`).
- Flutter: 312 pruebas en verde (reglas, flujos de recetas/menú/despensa, desbordamiento con
  texto 2× en las nuevas rutas). `flutter analyze` sin incidencias.
- Capturas revisadas: `recipes_light`, `recipe_detail_light`, `meal_plan_dark`, `pantry_light`.

## Pendiente / fuera de alcance
- Avisos push de caducidad (se mostrarán cuando exista el servicio de notificaciones, fase 15).
- Movimientos de despensa (historial) y descontar ingredientes al cocinar.
- Importar recetas desde URL (requiere servicio externo).
