-- Preferencias de notificaciones: aislamiento por usuario y horas de silencio.
begin;

select tests.create_user('alice@example.test', 'Alice') as alice \gset
select tests.create_user('bob@example.test', 'Bob') as bob \gset

set local role anon;
select tests.throws('select * from public.notification_preferences', '42501',
  'anon no puede leer preferencias de notificaciones');
reset role;

select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
insert into public.notification_preferences (
  user_id, cleaning_reminders, quiet_hours_start, quiet_hours_end
) values (:'alice', false, 22, 8);
select tests.is((select cleaning_reminders from public.notification_preferences where user_id = :'alice'),
  false, 'Alice guarda sus preferencias');
select tests.throws(format(
  $$insert into public.notification_preferences (user_id) values (%L)$$, :'bob'),
  '42501', 'Alice no puede crear preferencias para otro usuario');
select tests.throws(format(
  $$update public.notification_preferences set quiet_hours_start = 25 where user_id = %L$$, :'alice'),
  '23514', 'la hora de silencio va de 0 a 23');
select tests.throws(format(
  $$update public.notification_preferences set quiet_hours_end = null where user_id = %L$$, :'alice'),
  '23514', 'inicio y fin de silencio van juntos');
reset role;

select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
select tests.is((select count(*)::int from public.notification_preferences), 0,
  'Bob no ve las preferencias de Alice');
select tests.is(tests.affected(format(
  $$update public.notification_preferences set cleaning_reminders = true where user_id = %L$$, :'alice')), 0,
  'Bob no puede modificar las preferencias de Alice');
reset role;

rollback;
