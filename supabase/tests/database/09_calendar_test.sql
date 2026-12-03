-- Calendario: aislamiento, asistentes del hogar, validaciones y recordatorios.
begin;

select tests.create_user('alice@example.test', 'Alice') as alice \gset
select tests.create_user('bob@example.test', 'Bob') as bob \gset
select tests.create_user('dave@example.test', 'Dave') as dave \gset

insert into public.households (id, name, currency_code, time_zone) values
  ('00000000-0000-0000-0000-0000000000a1', 'Casa 1', 'EUR', 'Europe/Madrid'),
  ('00000000-0000-0000-0000-0000000000b2', 'Casa 2', 'EUR', 'UTC');
insert into public.household_members (household_id, user_id, role) values
  ('00000000-0000-0000-0000-0000000000a1', :'alice', 'owner'),
  ('00000000-0000-0000-0000-0000000000a1', :'bob', 'member'),
  ('00000000-0000-0000-0000-0000000000b2', :'dave', 'owner');
\set h1 '00000000-0000-0000-0000-0000000000a1'
\set h2 '00000000-0000-0000-0000-0000000000b2'
\set ev '00000000-0000-0000-0000-00000000e001'

set local role anon;
select tests.throws('select * from public.calendar_events', '42501', 'anon no puede leer eventos');
reset role;

-- ── Bob crea un evento con asistentes ──
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
insert into public.calendar_events (id, household_id, title, starts_at, ends_at, category, reminder_minutes)
values (:'ev', :'h1', 'Pediatra', '2026-12-10 15:00+00', '2026-12-10 16:00+00', 'health', 60);
select tests.is((select created_by from public.calendar_events where id = :'ev'), :'bob'::uuid,
  'la autoría la fija el servidor');
insert into public.calendar_event_attendees (event_id, household_id, user_id) values (:'ev', :'h1', :'alice');
select tests.is((select count(*)::int from public.calendar_event_attendees), 1, 'asistente del hogar añadido');
select tests.throws(format(
  $$insert into public.calendar_event_attendees (event_id, household_id, user_id) values (%L, %L, %L)$$,
  :'ev', :'h1', :'dave'), '23514', 'un asistente debe ser del hogar');
select tests.throws(format(
  $$insert into public.calendar_events (id, household_id, title, starts_at, ends_at) values (gen_random_uuid(), %L, 'x', '2026-12-10 16:00+00', '2026-12-10 15:00+00')$$,
  :'h1'), '23514', 'el fin no puede ser anterior al inicio');
select tests.throws(format(
  $$insert into public.calendar_events (id, household_id, title, starts_at, ends_at, recurrence) values (gen_random_uuid(), %L, 'x', now(), now(), 'hourly')$$,
  :'h1'), '23514', 'recurrencia no admitida');
select tests.throws(format(
  $$insert into public.calendar_events (id, household_id, title, starts_at, ends_at, recurrence_until) values (gen_random_uuid(), %L, 'x', now(), now(), '2027-01-01')$$,
  :'h1'), '23514', 'fin de recurrencia sin recurrencia');
select tests.throws(format(
  $$insert into public.calendar_events (id, household_id, title, starts_at, ends_at) values (gen_random_uuid(), %L, 'Intruso', now(), now())$$,
  :'h2'), '42501', 'no se crean eventos en otro hogar');
select tests.throws(format(
  $$insert into public.calendar_events (id, household_id, title, starts_at, ends_at) values (%L, %L, 'Duplicado', now(), now())$$,
  :'ev', :'h1'), '23505', 'el mismo evento no se crea dos veces (idempotente)');
select tests.throws(format(
  $$update public.calendar_events set created_by = %L where id = %L$$, :'alice', :'ev'),
  '42501', 'la autoría no se puede cambiar');
select tests.is(tests.affected(format(
  $$update public.calendar_events set title = 'Pediatra (Sofía)' where id = %L$$, :'ev')), 1,
  'un integrante edita eventos del hogar');
reset role;

-- ── Dave (otro hogar) no ve ni toca nada de H1 ──
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.calendar_events), 0, 'Dave no ve eventos de otro hogar');
select tests.is((select count(*)::int from public.calendar_event_attendees), 0, 'Dave no ve asistentes de otro hogar');
select tests.is(tests.affected(format($$delete from public.calendar_events where id = %L$$, :'ev')), 0,
  'Dave no puede borrar eventos de otro hogar');
select tests.throws(
  $$select * from private.due_event_reminders(now(), now() + interval '1 day')$$,
  '42501', 'los recordatorios solo los consulta el servidor');
reset role;

-- ── Recordatorios (service_role) ──
set local role service_role;
select tests.is(
  (select count(*)::int from private.due_event_reminders('2026-12-10 13:30+00', '2026-12-10 14:30+00')),
  1, 'recordatorio 60 min antes, solo para los asistentes');
select tests.is(
  (select user_id from private.due_event_reminders('2026-12-10 13:30+00', '2026-12-10 14:30+00')),
  :'alice'::uuid, 'el recordatorio va al asistente');
reset role;
update public.calendar_events set reminder_minutes = 0 where id = :'ev';
delete from public.calendar_event_attendees where event_id = :'ev';
set local role service_role;
select tests.is(
  (select count(*)::int from private.due_event_reminders('2026-12-10 15:00+00', '2026-12-10 15:01+00')),
  2, 'sin asistentes avisa a todo el hogar');
reset role;

-- Borrar el evento elimina sus asistentes (cascada).
delete from public.calendar_events where id = :'ev';
select tests.is((select count(*)::int from public.calendar_event_attendees where event_id = :'ev'), 0,
  'borrar el evento borra sus asistentes');

rollback;
