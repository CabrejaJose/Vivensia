# Fase 07 — Finanzas

**Estado:** EN REVISIÓN (modo continuo, 2026-12-03)

## Alcance entregado
- **Backend** (`20261203170000_finances.sql`): `finance_accounts` (compartida/personal con
  propietario), `finance_categories` (13 predeterminadas por hogar vía trigger + propias),
  `finance_transactions` (gasto/ingreso/liquidación, `numeric(14,2)` > 0, id del cliente para
  idempotencia), `finance_splits` (solo en cuentas compartidas, validado por trigger),
  `finance_budgets` (uno por categoría y mes) y `finance_recurring`.
- **Privacidad**: RLS con `private.can_see_account` / `private.can_see_transaction`: las cuentas
  personales y sus movimientos/recurrentes solo los ve su propietario, aun dentro del hogar.
- **Dominio** (sin Flutter): resumen mensual, gasto por categoría, saldo de cuenta, división a
  partes iguales sin perder céntimos, saldos entre integrantes, pagos sugeridos (voraz),
  equivalente mensual de recurrentes y avance de vencimientos respetando el fin de mes.
- **App**: pantalla **Finanzas** (sustituye "Próximamente"; `/module/finances` redirige):
  selector de mes, ingresos/gastos/balance, aviso de presupuesto superado, presupuestos,
  gasto por categoría, movimientos recientes. Subpantallas: Movimientos (eliminar),
  Cuentas (crear compartida/personal con saldo inicial), Presupuestos por categoría,
  Gastos recurrentes (total mensual, "Registrar pago" avanza el vencimiento) y
  Saldos entre integrantes (liquidar con un toque).
- Todo importe con `Money` (céntimos `int`) y la moneda del hogar; nada de `double` en importes.

## Pendiente (preparado)
- Importar extractos bancarios / OCR de recibos (requiere servicio externo).
- Divisiones no equitativas (porcentajes o importes) — el modelo `finance_splits` ya lo admite.
- Gráficos de evolución mensual.

## Validación
- BD: 151 aserciones (22 nuevas, incl. acceso cruzado y privacidad de cuentas personales).
- Flutter: 277/277 (reglas, repositorio en memoria, 9 flujos, desbordamiento de las 6 rutas
  nuevas a 360 dp con texto 2× y tablet, claro/oscuro). Capturas: 38 (5 nuevas, revisadas).
