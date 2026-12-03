-- Limpieza: aislamiento, integridad entre hogares, completados y rotación.
begin;

select tests.create_user('alice@example.test', 'Alice') as alice \gset
select tests.create_user('bob@example.test', 'Bob') as bob \gset
select tests.create_user('carol@example.test', 'Carol') as carol \gset
select tests.create_user('dave@example.test', 'Dave') as dave \gset

insert into public.households (id, name, currency_code, time_zone) values
  ('00000000-0000-0000-0000-0000000000a1', 'Casa 1', 'EUR', 'UTC'),
  ('00000000-0000-0000-0000-0000000000b2', 'Casa 2', 'EUR', 'UTC');
insert into public.household_members (household_id, user_id, role, joined_at) values
  ('00000000-0000-0000-0000-0000000000a1', :'alice', 'owner', now() - interval '3 days'),
  ('00000000-0000-0000-0000-0000000000a1', :'bob', 'member', now() - interval '2 days'),
  ('00000000-0000-0000-0000-0000000000a1', :'carol', 'member', now() - interval '1 day'),
  ('00000000-0000-0000-0000-0000000000b2', :'dave', 'owner', now());
\set h1 '00000000-0000-0000-0000-0000000000a1'
\set h2 '00000000-0000-0000-0000-0000000000b2'

insert into public.rooms (id, household_id, name) values
  ('00000000-0000-0000-0000-00000000c001', :'h1', 'Cocina'),
  ('00000000-0000-0000-0000-00000000d001', :'h2', 'Baño de Dave');
\set kitchen '00000000-0000-0000-0000-00000000c001'
\set dave_room '00000000-0000-0000-0000-00000000d001'

set local role anon;
select tests.throws('select * from public.rooms', '42501', 'anon no puede leer habitaciones');
reset role;

-- ── Bob (member de H1) gestiona la limpieza de su hogar ──
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
select tests.is((select count(*)::int from public.rooms), 1, 'Bob solo ve las habitaciones de su hogar');
insert into public.cleaning_tasks (id, household_id, room_id, name, frequency_days, assignee_id, rotate_assignee)
values ('00000000-0000-0000-0000-0000000e0001', :'h1', :'kitchen', 'Fregar', 1, :'alice', true);
\set task '00000000-0000-0000-0000-0000000e0001'
select tests.is((select count(*)::int from public.cleaning_tasks), 1, 'un member crea tareas en su hogar');
select tests.throws(format(
  $$insert into public.cleaning_tasks (household_id, room_id, name, frequency_days) values (%L, %L, 'x', 7)$$,
  :'h1', :'dave_room'), '23503', 'no se puede usar una habitación de otro hogar');
select tests.throws(format(
  $$insert into public.cleaning_tasks (household_id, room_id, name, frequency_days, assignee_id) values (%L, %L, 'x', 7, %L)$$,
  :'h1', :'kitchen', :'dave'), '23514', 'el responsable debe ser del hogar');
select tests.throws(format(
  $$insert into public.cleaning_tasks (household_id, room_id, name, frequency_days) values (%L, %L, 'x', 0)$$,
  :'h1', :'kitchen'), '23514', 'la frecuencia debe ser de 1 a 365 días');
select tests.throws(format(
  $$insert into public.rooms (household_id, name) values (%L, 'Intrusa')$$, :'h2'),
  '42501', 'no se pueden crear habitaciones en otro hogar');
select tests.throws(format(
  $$update public.cleaning_tasks set household_id = %L where id = %L$$, :'h2', :'task'),
  '42501', 'no se puede mover una tarea a otro hogar');

-- Completar (en su nombre) actualiza la tarea y rota el responsable.
insert into public.task_completions (id, household_id, task_id, completed_by)
values ('00000000-0000-0000-0000-0000000f0001', :'h1', :'task', :'bob');
select tests.ok((select last_completed_at is not null from public.cleaning_tasks where id = :'task'),
  'completar registra la última limpieza');
select tests.is((select assignee_id from public.cleaning_tasks where id = :'task'), :'bob'::uuid,
  'con rotación pasa al siguiente integrante (Alice → Bob)');
select tests.throws(format(
  $$insert into public.task_completions (id, household_id, task_id, completed_by) values ('00000000-0000-0000-0000-0000000f0001', %L, %L, %L)$$,
  :'h1', :'task', :'bob'), '23505', 'el mismo completado no se registra dos veces (idempotente)');
select tests.throws(format(
  $$insert into public.task_completions (id, household_id, task_id, completed_by) values (gen_random_uuid(), %L, %L, %L)$$,
  :'h1', :'task', :'alice'), '42501', 'no se puede completar en nombre de otra persona');
reset role;

-- Carol completa: rota de Bob a Carol; luego vuelve circularmente a Alice.
select set_config('request.jwt.claim.sub', :'carol', true);
set local role authenticated;
insert into public.task_completions (id, household_id, task_id, completed_by)
values ('00000000-0000-0000-0000-0000000f0002', :'h1', :'task', :'carol');
select tests.is((select assignee_id from public.cleaning_tasks where id = :'task'), :'carol'::uuid,
  'rotación: Bob → Carol');
insert into public.task_completions (id, household_id, task_id, completed_by)
values ('00000000-0000-0000-0000-0000000f0003', :'h1', :'task', :'carol');
select tests.is((select assignee_id from public.cleaning_tasks where id = :'task'), :'alice'::uuid,
  'rotación circular: Carol → Alice');
select tests.is(tests.affected(
  $$delete from public.task_completions where id = '00000000-0000-0000-0000-0000000f0001'$$), 0,
  'un member no puede deshacer el completado de otra persona');
select tests.is(tests.affected(
  $$delete from public.task_completions where id = '00000000-0000-0000-0000-0000000f0003'$$), 1,
  'cada quien puede deshacer el suyo');
reset role;

select tests.is((select last_completed_at from public.cleaning_tasks where id = :'task'),
  (select max(completed_at) from public.task_completions where task_id = :'task'),
  'deshacer recalcula la última limpieza');

-- ── Dave (otro hogar) no ve ni toca nada de H1 ──
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.cleaning_tasks where household_id = :'h1'), 0,
  'otro hogar no ve las tareas');
select tests.is((select count(*)::int from public.task_completions where household_id = :'h1'), 0,
  'otro hogar no ve el historial');
select tests.is(tests.affected(format('delete from public.rooms where id = %L', :'kitchen')), 0,
  'otro hogar no puede borrar habitaciones');
select tests.throws(format(
  $$insert into public.task_completions (id, household_id, task_id, completed_by) values (gen_random_uuid(), %L, %L, %L)$$,
  :'h1', :'task', :'dave'), '42501', 'otro hogar no puede completar tareas');
reset role;

-- Borrar la habitación borra sus tareas e historial (cascada).
delete from public.rooms where id = :'kitchen';
select tests.is((select count(*)::int from public.task_completions where task_id = :'task'), 0,
  'borrar la habitación borra tareas e historial');

rollback;
