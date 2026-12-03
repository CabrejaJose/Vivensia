-- Automatizaciones: aislamiento por hogar, reglas y registro de ejecuciones.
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
\set r1 '00000000-0000-0000-0000-00000000f101'

set local role anon;
select tests.throws('select * from public.household_automation_rules', '42501',
  'anon no puede leer reglas de automatización');
select tests.throws('select * from public.automation_runs', '42501',
  'anon no puede leer ejecuciones');
reset role;

-- Alice configura reglas y registra ejecución.
select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
insert into public.household_automation_rules (household_id, rule_key, enabled)
values (:'h1', 'cleaning_to_points', true);
select tests.is((select enabled from public.household_automation_rules where household_id = :'h1'),
  true, 'Alice activa una regla en su hogar');
select tests.throws(format(
  $$insert into public.household_automation_rules (household_id, rule_key, enabled) values (%L, 'cleaning_to_points', true)$$,
  :'h2'), '42501', 'Alice no puede configurar reglas en otro hogar');
select tests.throws(format(
  $$insert into public.household_automation_rules (household_id, rule_key, enabled) values (%L, 'desconocida', true)$$,
  :'h1'), '23514', 'clave de regla no admitida');

insert into public.automation_runs (id, household_id, rule_key, summary, source_ref_id, target_ref_id)
values (:'r1', :'h1', 'cleaning_to_points', '+20 pts por Limpiar cocina', 'comp-1', 'pt-1');
select tests.is((select triggered_by from public.automation_runs where id = :'r1'), :'alice'::uuid,
  'triggered_by lo fija el servidor');
reset role;

-- Bob (member) ve las reglas de su hogar, pero no puede borrar ejecuciones de Alice.
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
select tests.is((select count(*)::int from public.household_automation_rules), 1,
  'Bob ve las reglas de su hogar');
select tests.is(tests.affected(format(
  $$delete from public.automation_runs where id = %L$$, :'r1')), 0,
  'un member no borra la ejecución de otra persona');
reset role;

-- Dave (H2) no ve nada de H1.
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.household_automation_rules), 0,
  'Dave no ve reglas de otro hogar');
select tests.is((select count(*)::int from public.automation_runs), 0,
  'Dave no ve ejecuciones de otro hogar');
reset role;

rollback;
