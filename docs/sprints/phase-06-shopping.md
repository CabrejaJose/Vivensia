# Fase 06 — Compras

**Estado:** EN REVISIÓN (modo continuo, 2026-12-03)

## Alcance entregado
- **Backend** (`20261203160000_shopping.sql`): `shopping_lists`, `shopping_items` (cantidad
  `numeric(10,3)`, precio `numeric(12,2)`, pasillo, nota, comprado), `products` (catálogo del hogar:
  veces comprado, último precio, unidad, `barcode` preparado para el escáner) y `loyalty_cards`.
  Triggers: autoría y marca de compra las fija el servidor; marcar como comprado alimenta el
  catálogo sin duplicar por mayúsculas/espacios. `shopping_items` publicada en **Realtime**.
- **Dinero exacto**: `Money` (céntimos `int`, parseo de "1.250,50"/"1,250.50", conversión de
  `numeric` sin coma flotante, símbolos inequívocos RD$, MX$, COL$…).
- **Dominio**: pasillo sugerido por palabras clave (es/en), agrupación por recorrido de
  supermercado, coste estimado de pendientes, detección de duplicados.
- **App**: pestaña **Compras** real (varias listas, agrupación por pasillo, estimado en la moneda
  del hogar, añadir rápido con frecuentes, marcar/desmarcar, "Quitar comprados", editar
  cantidad/unidad/precio/pasillo/nota) y **Tarjetas de fidelidad** (número copiable).
- Repositorios Supabase (Realtime con `stream()`) y en memoria (demo: lista de 8 productos).

## Pendiente (preparado)
- Escáner de códigos de barras (columna `barcode`; falta integrar cámara, p. ej. `mobile_scanner`).
- Mostrar la tarjeta de fidelidad como código de barras escaneable en caja.

## Validación
- BD: 129 aserciones (20 nuevas). Flutter: 255/255. Capturas: 33.
