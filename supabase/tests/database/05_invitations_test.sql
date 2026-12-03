-- Invitaciones: creación por rol, canje, caducidad, reutilización y aislamiento.
begin;

select tests.create_user('alice@example.test', 'Alice') as alice \gset
select tests.create_user('bob@example.test', 'Bob') as bob \gset
select tests.create_user('carol@example.test', 'Carol') as carol \gset
select tests.create_user('dave@example.test', 'Dave') as dave \gset
select tests.create_user('erin@example.test', 'Erin') as erin \gset

insert into public.households (id, name, currency_code, time_zone, created_by) values
  ('00000000-0000-0000-0000-0000000000a1', 'Casa 1', 'EUR', 'UTC', :'alice'),
  ('00000000-0000-0000-0000-0000000000b2', 'Casa 2', 'EUR', 'UTC', :'dave');
insert into public.household_members (household_id, user_id, role) values
  ('00000000-0000-0000-0000-0000000000a1', :'alice', 'owner'),
  ('00000000-0000-0000-0000-0000000000a1', :'bob', 'admin'),
  ('00000000-0000-0000-0000-0000000000b2', :'dave', 'owner');
\set h1 '00000000-0000-0000-0000-0000000000a1'
\set h2 '00000000-0000-0000-0000-0000000000b2'

set local role anon;
select tests.throws(format($$select public.create_household_invitation(%L)$$, :'h1'), '42501',
  'anon no puede crear invitaciones');
select tests.throws($$select public.accept_household_invitation('AAAAAAAA')$$, '42501',
  'anon no puede canjear invitaciones');
reset role;

-- ── Alice (owner) ──
select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
select (public.create_household_invitation(:'h1', 'admin')).code as admin_code \gset
select (public.create_household_invitation(:'h1')).code as member_code \gset
select tests.ok(:'member_code' ~ '^[A-HJ-NP-Z2-9]{8}$', 'el código tiene 8 símbolos sin ambigüedades');
select tests.ok(:'admin_code' <> :'member_code', 'cada invitación tiene un código distinto');
select tests.throws(format($$select public.create_household_invitation(%L, 'owner')$$, :'h1'), '42501',
  'nadie puede invitar como owner');
select tests.throws(format($$select public.create_household_invitation(%L)$$, :'h2'), '42501',
  'no se puede invitar a un hogar ajeno');
select tests.throws(format(
  $$insert into public.household_invitations (household_id, code) values (%L, 'ABCDEFGH')$$, :'h1'),
  '42501', 'no se pueden insertar invitaciones directamente');
select tests.is((select count(*)::int from public.household_invitations), 2,
  'el owner ve las invitaciones de su hogar');
reset role;

-- ── Bob (admin) solo invita members ──
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
select tests.throws(format($$select public.create_household_invitation(%L, 'admin')$$, :'h1'), '42501',
  'un admin no puede invitar admins');
select tests.ok((public.create_household_invitation(:'h1')).id is not null, 'un admin puede invitar members');
reset role;

-- ── Dave (otro hogar) no ve invitaciones de H1 ──
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.household_invitations where household_id = :'h1'), 0,
  'otro hogar no ve las invitaciones');
select tests.is(tests.affected(format('delete from public.household_invitations where household_id = %L', :'h1')), 0,
  'otro hogar no puede revocarlas');
reset role;

-- ── Carol canjea la invitación de member ──
select set_config('request.jwt.claim.sub', :'carol', true);
set local role authenticated;
select tests.is((select count(*)::int from public.household_invitations), 0,
  'quien no es owner/admin no ve invitaciones');
select tests.is(public.accept_household_invitation(lower(' ' || :'member_code' || ' ')), :'h1'::uuid,
  'canjear (sin distinguir mayúsculas ni espacios) devuelve el hogar');
select tests.is((select role::text from public.household_members where household_id = :'h1' and user_id = :'carol'),
  'member', 'entra con el rol de la invitación');
select tests.throws(format($$select public.accept_household_invitation(%L)$$, :'admin_code'), 'P0001',
  'un integrante no puede volver a unirse (already_member)');
reset role;

-- ── Erin intenta reutilizar códigos ──
select set_config('request.jwt.claim.sub', :'erin', true);
set local role authenticated;
select tests.throws(format($$select public.accept_household_invitation(%L)$$, :'member_code'), 'P0001',
  'un código ya usado no sirve otra vez');
select tests.throws($$select public.accept_household_invitation('ZZZZZZZZ')$$, 'P0001',
  'un código inexistente da el mismo error');
reset role;

-- Caducidad (como servicio, se envejece la invitación).
update public.household_invitations
   set created_at = now() - interval '8 days', expires_at = now() - interval '1 day'
 where code = :'admin_code';
select set_config('request.jwt.claim.sub', :'erin', true);
set local role authenticated;
select tests.throws(format($$select public.accept_household_invitation(%L)$$, :'admin_code'), 'P0001',
  'una invitación caducada no sirve');
reset role;

-- Revocación por el owner.
select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
select (public.create_household_invitation(:'h1')).code as revoked_code \gset
select tests.is(tests.affected(format('delete from public.household_invitations where code = %L', :'revoked_code')), 1,
  'el owner puede revocar una invitación');
reset role;
select set_config('request.jwt.claim.sub', :'erin', true);
set local role authenticated;
select tests.throws(format($$select public.accept_household_invitation(%L)$$, :'revoked_code'), 'P0001',
  'una invitación revocada no sirve');
reset role;

rollback;
