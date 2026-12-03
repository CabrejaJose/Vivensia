-- Finanzas: privacidad de cuentas personales, aislamiento, división y exactitud.
begin;

select tests.create_user('alice@example.test', 'Alice') as alice \gset
select tests.create_user('bob@example.test', 'Bob') as bob \gset
select tests.create_user('dave@example.test', 'Dave') as dave \gset

insert into public.households (id, name, currency_code, time_zone) values
  ('00000000-0000-0000-0000-0000000000a1', 'Casa 1', 'DOP', 'UTC'),
  ('00000000-0000-0000-0000-0000000000b2', 'Casa 2', 'USD', 'UTC');
insert into public.household_members (household_id, user_id, role) values
  ('00000000-0000-0000-0000-0000000000a1', :'alice', 'owner'),
  ('00000000-0000-0000-0000-0000000000a1', :'bob', 'member'),
  ('00000000-0000-0000-0000-0000000000b2', :'dave', 'owner');
\set h1 '00000000-0000-0000-0000-0000000000a1'
\set h2 '00000000-0000-0000-0000-0000000000b2'

select tests.is((select count(*)::int from public.finance_categories where household_id = :'h1'), 13,
  'cada hogar nace con sus categorías del sistema');
select id as groceries from public.finance_categories where household_id = :'h1' and system_key = 'groceries' \gset
select id as dave_cat from public.finance_categories where household_id = :'h2' and system_key = 'groceries' \gset

-- ── Alice crea una cuenta compartida y una personal ──
select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
insert into public.finance_accounts (id, household_id, name, visibility, owner_id, currency_code) values
  ('00000000-0000-0000-0000-00000000ac01', :'h1', 'Cuenta de la casa', 'shared', :'alice', 'DOP'),
  ('00000000-0000-0000-0000-00000000ac02', :'h1', 'Mi cuenta', 'personal', :'alice', 'DOP');
\set shared '00000000-0000-0000-0000-00000000ac01'
\set personal '00000000-0000-0000-0000-00000000ac02'
select tests.throws(format(
  $$insert into public.finance_accounts (household_id, name, owner_id, currency_code) values (%L, 'x', %L, 'DOP')$$,
  :'h1', :'bob'), '42501', 'no se crean cuentas a nombre de otra persona');

insert into public.finance_transactions (id, household_id, account_id, category_id, kind, amount) values
  ('00000000-0000-0000-0000-0000000f1001', :'h1', :'shared', :'groceries', 'expense', 1500.10),
  ('00000000-0000-0000-0000-0000000f1002', :'h1', :'personal', :'groceries', 'expense', 999.99);
select tests.is((select paid_by from public.finance_transactions where id = '00000000-0000-0000-0000-0000000f1001'),
  :'alice'::uuid, 'quien registra queda como pagador por defecto');
select tests.is((select sum(amount) from public.finance_transactions), 2500.09::numeric,
  'los importes son exactos (sin coma flotante)');
insert into public.finance_splits (transaction_id, household_id, user_id, amount) values
  ('00000000-0000-0000-0000-0000000f1001', :'h1', :'alice', 750.05),
  ('00000000-0000-0000-0000-0000000f1001', :'h1', :'bob', 750.05);
select tests.throws(format(
  $$insert into public.finance_splits (transaction_id, household_id, user_id, amount) values ('00000000-0000-0000-0000-0000000f1002', %L, %L, 10)$$,
  :'h1', :'bob'), '23514', 'no se dividen gastos de cuentas personales');
select tests.throws(format(
  $$insert into public.finance_transactions (id, household_id, account_id, kind, amount) values (gen_random_uuid(), %L, %L, 'expense', 0)$$,
  :'h1', :'shared'), '23514', 'el importe debe ser mayor que 0');
select tests.throws(format(
  $$insert into public.finance_transactions (id, household_id, account_id, category_id, kind, amount) values (gen_random_uuid(), %L, %L, %L, 'expense', 5)$$,
  :'h1', :'shared', :'dave_cat'), '23503', 'no se usan categorías de otro hogar');
select tests.throws(format(
  $$insert into public.finance_categories (household_id, kind, system_key) values (%L, 'expense', 'hack')$$, :'h1'),
  '42501', 'los usuarios no crean categorías del sistema');
insert into public.finance_categories (household_id, kind, name) values (:'h1', 'expense', 'Mascotas');
insert into public.finance_budgets (household_id, category_id, month, amount)
values (:'h1', :'groceries', '2026-12-01', 20000);
select tests.throws(format(
  $$insert into public.finance_budgets (household_id, category_id, month, amount) values (%L, %L, '2026-12-01', 1)$$,
  :'h1', :'groceries'), '23505', 'un presupuesto por categoría y mes');
select tests.throws(format(
  $$insert into public.finance_budgets (household_id, category_id, month, amount) values (%L, %L, '2026-12-15', 1)$$,
  :'h1', :'groceries'), '23514', 'el presupuesto es mensual (día 1)');
insert into public.finance_recurring (household_id, account_id, name, amount, frequency, next_due_on, is_subscription)
values (:'h1', :'personal', 'Streaming', 9.99, 'monthly', '2026-12-20', true);
reset role;

-- ── Bob (mismo hogar) no ve lo personal de Alice ──
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
select tests.is((select array_agg(name) from public.finance_accounts), array['Cuenta de la casa'],
  'Bob ve la cuenta compartida pero no la personal de Alice');
select tests.is((select count(*)::int from public.finance_transactions), 1,
  'Bob no ve los movimientos de la cuenta personal de Alice');
select tests.is((select count(*)::int from public.finance_recurring), 0,
  'Bob no ve las suscripciones personales de Alice');
select tests.is((select count(*)::int from public.finance_splits), 2, 'Bob ve la división del gasto compartido');
select tests.is(tests.affected(format('delete from public.finance_accounts where id = %L', :'personal')), 0,
  'Bob no puede borrar la cuenta personal de Alice');
select tests.is(tests.affected(format('delete from public.finance_accounts where id = %L', :'shared')), 0,
  'un member no borra cuentas compartidas ajenas');
select tests.throws(format(
  $$insert into public.finance_transactions (id, household_id, account_id, kind, amount) values (gen_random_uuid(), %L, %L, 'expense', 5)$$,
  :'h1', :'personal'), '42501', 'Bob no puede registrar en la cuenta personal de Alice');
insert into public.finance_transactions (id, household_id, account_id, kind, amount)
values ('00000000-0000-0000-0000-0000000f1003', :'h1', :'shared', 'settlement', 750.05);
select tests.is((select count(*)::int from public.finance_budgets), 1, 'los presupuestos son del hogar');
reset role;

-- ── Dave (otro hogar) no ve nada ──
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.finance_accounts where household_id = :'h1'), 0, 'otro hogar no ve cuentas');
select tests.is((select count(*)::int from public.finance_transactions where household_id = :'h1'), 0, 'otro hogar no ve movimientos');
select tests.is((select count(*)::int from public.finance_categories where household_id = :'h1'), 0, 'otro hogar no ve categorías');
select tests.is((select count(*)::int from public.finance_budgets where household_id = :'h1'), 0, 'otro hogar no ve presupuestos');
reset role;

rollback;
