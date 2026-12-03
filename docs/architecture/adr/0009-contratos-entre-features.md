# ADR 0009 · Contratos entre features (core) con puentes en `app/`

- Estado: Aceptado
- Fecha: 2026-12-03

## Contexto

Recetas y Despensa necesitan "añadir lo que falta a la lista de compras". La regla de
AGENTS.md prohíbe que un feature importe pantallas o widgets de otro, y `domain` no puede
depender de otros features.

## Decisión

- El contrato vive en `lib/core/contracts/` (`ShoppingListSink`, `ShoppingRequest`,
  `ShoppingSinkFailure`). Es Dart puro y lo define quien lo **consume**.
- La implementación vive en `lib/app/integrations/` (`shopping_bridge.dart`). Es la única capa
  que conoce ambos features y adapta el contrato a las acciones de Compras
  (`addByName`, que ya deduplica por nombre).
- El feature consumidor (cocina) solo depende de `core` mediante `shoppingListSinkProvider`.

## Consecuencias

- Cocina se prueba con el puente real y repositorios en memoria, o con un `ShoppingListSink`
  falso.
- Futuras integraciones (mantenimiento → calendario, panel de inicio) siguen el mismo patrón.
- El puente lee los productos de la lista directamente del repositorio (no de un provider
  pausado) para evitar esperas indefinidas en Riverpod 3.
