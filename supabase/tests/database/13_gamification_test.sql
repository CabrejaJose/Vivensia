-- Gamificación y carga doméstica: aislamiento por hogar, puntos y compañero.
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
\set p1 '00000000-0000-0000-0000-00000000c001'
\set p2 '00000000-0000-0000-0000-00000000c002'

-- Anon bloqueado.
set local role anon;
select tests.throws('select * from public.household_companions', '42501', 'anon no puede leer compañero');
select tests.throws('select * from public.household_activity_points', '42501', 'anon no puede leer puntos');
reset role;

-- Alice configura el compañero y registra puntos.
select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
insert into public.household_companions (household_id, name, weekly_goal)
values (:'h1', 'Helecho', 120);
select tests.is((select name from public.household_companions where household_id = :'h1'), 'Helecho',
  'Alice crea el compañero del hogar');
select tests.throws(format(
  $$update public.household_companions set weekly_goal = 5 where household_id = %L$$,
  :'h1'), '23514', 'la meta semanal mínima es 20');
select tests.throws(format(
  $$insert into public.household_companions (household_id, name) values (%L, 'Intruso')$$,
  :'h2'), '42501', 'no se configura el compañero de otro hogar');

insert into public.household_activity_points (id, household_id, user_id, source, points, note, earned_on)
values (:'p1', :'h1', null, 'cleaning', 25, 'Cocina', '2026-11-24');
select tests.is((select user_id from public.household_activity_points where id = :'p1'), :'alice'::uuid,
  'user_id nulo se sella con el usuario actual');
select tests.throws(format(
  $$insert into public.household_activity_points (id, household_id, user_id, source, points) values (gen_random_uuid(), %L, %L, 'cleaning', 10)$$,
  :'h1', :'dave'), '23514', 'no se registran puntos para alguien fuera del hogar');
select tests.throws(format(
  $$insert into public.household_activity_points (id, household_id, source, points) values (gen_random_uuid(), %L, 'cleaning', 0)$$,
  :'h1'), '23514', 'los puntos deben ser positivos');
select tests.throws(format(
  $$insert into public.household_activity_points (id, household_id, source, points) values (gen_random_uuid(), %L, 'juego', 10)$$,
  :'h1'), '23514', 'origen no admitido');
reset role;

-- Bob (member) registra sus puntos, no puede registrar por Alice ni borrar los de Alice.
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
select tests.is((select count(*)::int from public.household_activity_points), 1,
  'Bob ve la actividad de su hogar');
select tests.throws(format(
  $$insert into public.household_activity_points (id, household_id, user_id, source, points) values (gen_random_uuid(), %L, %L, 'shopping', 15)$$,
  :'h1', :'alice'), '42501', 'un member no registra puntos en nombre de otro');
insert into public.household_activity_points (id, household_id, user_id, source, points, earned_on)
values (:'p2', :'h1', :'bob', 'shopping', 20, '2026-11-24');
select tests.is(tests.affected(format(
  $$delete from public.household_activity_points where id = %L$$, :'p1')), 0,
  'un member no borra puntos de otra persona');
select tests.is(tests.affected(format(
  $$delete from public.household_activity_points where id = %L$$, :'p2')), 1,
  'cada quien puede deshacer sus puntos');
reset role;

-- Dave (H2) no ve nada de H1.
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.household_companions), 0, 'Dave no ve compañeros ajenos');
select tests.is((select count(*)::int from public.household_activity_points), 0, 'Dave no ve puntos ajenos');
select tests.is(tests.affected(format(
  $$delete from public.household_activity_points where id = %L$$, :'p1')), 0,
  'Dave no puede borrar puntos ajenos');
reset role;

rollback;
