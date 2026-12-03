-- Mantenimiento: aislamiento, integridad entre hogares, historial y garantías.
begin;

select tests.create_user('alice@example.test', 'Alice') as alice \gset
select tests.create_user('bob@example.test', 'Bob') as bob \gset
select tests.create_user('dave@example.test', 'Dave') as dave \gset

insert into public.households (id, name, currency_code, time_zone) values
  ('00000000-0000-0000-0000-0000000000a1', 'Casa 1', 'EUR', 'UTC'),
  ('00000000-0000-0000-0000-0000000000b2', 'Casa 2', 'EUR', 'UTC');
insert into public.household_members (household_id, user_id, role) values
  ('00000000-0000-0000-0000-0000000000a1', :'alice', 'owner'),
  ('00000000-0000-0000-0000-0000000000a1', :'bob', 'member'),
  ('00000000-0000-0000-0000-0000000000b2', :'dave', 'owner');
\set h1 '00000000-0000-0000-0000-0000000000a1'
\set h2 '00000000-0000-0000-0000-0000000000b2'
\set boiler '00000000-0000-0000-0000-00000000e001'
\set dave_asset '00000000-0000-0000-0000-00000000e002'
\set task '00000000-0000-0000-0000-00000000e101'
\set dave_task '00000000-0000-0000-0000-00000000e102'
\set log1 '00000000-0000-0000-0000-00000000e201'
\set log2 '00000000-0000-0000-0000-00000000e202'

insert into public.home_assets (id, household_id, name) values (:'dave_asset', :'h2', 'Coche de Dave');
insert into public.maintenance_tasks (id, household_id, title, first_due_on)
values (:'dave_task', :'h2', 'ITV', '2026-12-01');

set local role anon;
select tests.throws('select * from public.home_assets', '42501', 'anon no puede leer equipos');
select tests.throws('select * from public.maintenance_tasks', '42501', 'anon no puede leer revisiones');
select tests.throws('select * from public.maintenance_logs', '42501', 'anon no puede leer el historial');
reset role;

-- ── Alice (owner de H1) registra un equipo y su revisión ──
select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
insert into public.home_assets (id, household_id, name, category, brand, purchased_on, warranty_until)
values (:'boiler', :'h1', 'Caldera', 'home', 'Marca X', '2025-01-10', '2027-01-10');
select tests.is((select count(*)::int from public.home_assets), 1, 'Alice solo ve los equipos de su hogar');
select tests.throws(format(
  $$insert into public.home_assets (id, household_id, name, category) values (gen_random_uuid(), %L, 'Tostadora', 'cocina')$$,
  :'h1'), '23514', 'categoría no admitida');
select tests.throws(format(
  $$insert into public.home_assets (id, household_id, name, purchased_on, warranty_until) values (gen_random_uuid(), %L, 'Tele', '2026-05-01', '2026-01-01')$$,
  :'h1'), '23514', 'la garantía no puede terminar antes de la compra');
select tests.throws(format(
  $$insert into public.home_assets (id, household_id, name) values (gen_random_uuid(), %L, 'Intruso')$$,
  :'h2'), '42501', 'no se crean equipos en otro hogar');

insert into public.maintenance_tasks (id, household_id, asset_id, title, interval_months, first_due_on)
values (:'task', :'h1', :'boiler', 'Revisión anual de la caldera', 12, '2026-11-01');
select tests.throws(format(
  $$insert into public.maintenance_tasks (id, household_id, asset_id, title, first_due_on) values (gen_random_uuid(), %L, %L, 'Robo', '2026-12-01')$$,
  :'h1', :'dave_asset'), '23503', 'no se ligan revisiones a equipos de otro hogar');
select tests.throws(format(
  $$insert into public.maintenance_tasks (id, household_id, title, interval_months, first_due_on) values (gen_random_uuid(), %L, 'x', 0, '2026-12-01')$$,
  :'h1'), '23514', 'el intervalo va de 1 a 120 meses');
select tests.throws(
  $$update public.maintenance_tasks set last_done_on = '2026-01-01'$$,
  '42501', 'la última revisión no se escribe a mano');
reset role;

-- ── Bob (member) registra que se hizo; el servidor fija autor y fecha ──
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
insert into public.maintenance_logs (id, household_id, task_id, done_on, cost, note)
values (:'log1', :'h1', :'task', '2026-11-05', 89.90, 'Técnico oficial');
select tests.is((select done_by from public.maintenance_logs where id = :'log1'), :'bob'::uuid,
  'el autor lo fija el servidor');
select tests.is((select last_done_on from public.maintenance_tasks where id = :'task'), '2026-11-05'::date,
  'registrar actualiza la última revisión');
select tests.is((select cost from public.maintenance_logs where id = :'log1'), 89.90::numeric,
  'el coste se guarda exacto');
select tests.throws(format(
  $$insert into public.maintenance_logs (id, household_id, task_id, done_on, cost) values (gen_random_uuid(), %L, %L, '2026-11-06', -1)$$,
  :'h1', :'task'), '23514', 'el coste no puede ser negativo');
select tests.throws(format(
  $$insert into public.maintenance_logs (id, household_id, task_id, done_on) values (gen_random_uuid(), %L, %L, '2026-11-06')$$,
  :'h1', :'dave_task'), '23503', 'no se registran revisiones de otro hogar');
reset role;

-- Alice registra otra posterior; Bob no puede deshacer la de Alice.
select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
insert into public.maintenance_logs (id, household_id, task_id, done_on)
values (:'log2', :'h1', :'task', '2026-11-20');
select tests.is((select last_done_on from public.maintenance_tasks where id = :'task'), '2026-11-20'::date,
  'la última revisión es la más reciente');
reset role;

select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
select tests.is(tests.affected(format($$delete from public.maintenance_logs where id = %L$$, :'log2')), 0,
  'un member no deshace la revisión de otra persona');
reset role;

select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
select tests.is(tests.affected(format($$delete from public.maintenance_logs where id = %L$$, :'log2')), 1,
  'cada quien deshace la suya');
select tests.is((select last_done_on from public.maintenance_tasks where id = :'task'), '2026-11-05'::date,
  'deshacer recalcula la última revisión');
reset role;

-- ── Dave no ve nada de H1 ──
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.home_assets where household_id = :'h1'), 0,
  'Dave no ve equipos de otro hogar');
select tests.is((select count(*)::int from public.maintenance_logs), 0, 'Dave no ve el historial de otro hogar');
select tests.is(tests.affected(format($$delete from public.maintenance_tasks where id = %L$$, :'task')), 0,
  'Dave no puede borrar revisiones de otro hogar');
reset role;

-- Borrar un equipo borra sus revisiones y su historial.
delete from public.home_assets where id = :'boiler';
select tests.is((select count(*)::int from public.maintenance_tasks where id = :'task'), 0,
  'borrar el equipo borra sus revisiones');
select tests.is((select count(*)::int from public.maintenance_logs where task_id = :'task'), 0,
  'y su historial');

rollback;
