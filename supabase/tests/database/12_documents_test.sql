-- Documentos: aislamiento por hogar, privacidad estricta y validación de adjuntos.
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
\set doc_shared '00000000-0000-0000-0000-00000000d001'
\set doc_bob_priv '00000000-0000-0000-0000-00000000d002'
\set doc_dave '00000000-0000-0000-0000-00000000d003'

-- Documento de Dave en H2.
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
insert into public.documents (id, household_id, title, visibility, category)
values (:'doc_dave', :'h2', 'Escritura de Dave', 'shared', 'home');
reset role;

-- Anon no puede leer.
set local role anon;
select tests.throws('select * from public.documents', '42501', 'anon no puede leer documentos');
reset role;

-- ── Alice (owner de H1) crea un documento compartido con adjunto válido ──
select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
insert into public.documents (
  id, household_id, title, visibility, category, expires_on, storage_path, mime_type, size_bytes
) values (
  :'doc_shared', :'h1', 'Contrato de alquiler', 'shared', 'home', '2027-06-01',
  '00000000-0000-0000-0000-0000000000a1/00000000-0000-0000-0000-00000000d001/contrato.pdf',
  'application/pdf', 245000
);
select tests.is((select owner_id from public.documents where id = :'doc_shared'), :'alice'::uuid,
  'owner_id lo fija el servidor');
select tests.is((select count(*)::int from public.documents), 1,
  'Alice solo ve los documentos de su hogar');
select tests.throws(format(
  $$insert into public.documents (id, household_id, title) values (gen_random_uuid(), %L, 'Intruso')$$,
  :'h2'), '42501', 'no se crean documentos en otro hogar');
select tests.throws(format(
  $$insert into public.documents (id, household_id, title, category) values (gen_random_uuid(), %L, 'x', 'otro')$$,
  :'h1'), '23514', 'categoría no admitida');
select tests.throws(format(
  $$insert into public.documents (id, household_id, title, storage_path, mime_type, size_bytes)
    values (gen_random_uuid(), %L, 'Mal', 'otra/ruta.pdf', 'application/pdf', 100)$$,
  :'h1'), '23514', 'la ruta debe pertenecer al hogar y al documento');
select tests.throws(format(
  $$insert into public.documents (id, household_id, title, storage_path, mime_type, size_bytes)
    values ('00000000-0000-0000-0000-00000000d099', %L, 'Mal',
      '00000000-0000-0000-0000-0000000000a1/00000000-0000-0000-0000-00000000d099/../x.pdf',
      'application/pdf', 100)$$,
  :'h1'), '23514', 'la ruta no admite path traversal (..)');
select tests.throws(format(
  $$insert into public.documents (id, household_id, title, storage_path, mime_type, size_bytes)
    values ('00000000-0000-0000-0000-00000000d098', %L, 'Exe',
      '00000000-0000-0000-0000-0000000000a1/00000000-0000-0000-0000-00000000d098/a.exe',
      'application/x-msdownload', 100)$$,
  :'h1'), '23514', 'MIME fuera de la lista blanca rechazado');
select tests.throws(format(
  $$insert into public.documents (id, household_id, title, storage_path, mime_type, size_bytes)
    values ('00000000-0000-0000-0000-00000000d097', %L, 'Enorme',
      '00000000-0000-0000-0000-0000000000a1/00000000-0000-0000-0000-00000000d097/big.pdf',
      'application/pdf', 25000000)$$,
  :'h1'), '23514', 'el tamaño máximo es 20 MB');
select tests.throws(format(
  $$update public.documents set owner_id = %L where id = %L$$,
  :'bob', :'doc_shared'), '42501', 'owner_id no se puede modificar');
reset role;

-- ── Bob (member de H1) ve el compartido, crea uno privado y no puede secuestrar ──
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
select tests.is((select count(*)::int from public.documents), 1, 'Bob ve el documento compartido');
insert into public.documents (id, household_id, title, visibility, category)
values (:'doc_bob_priv', :'h1', 'Pasaporte de Bob', 'private', 'identity');
select tests.is((select count(*)::int from public.documents), 2, 'Bob ve el compartido y su privado');
select tests.throws(format(
  $$update public.documents set visibility = 'private' where id = %L$$,
  :'doc_shared'), '42501', 'Bob no puede pasar a privado un documento ajeno');
select tests.is(tests.affected(format(
  $$update public.documents set notes = 'Renovar en mayo' where id = %L$$,
  :'doc_shared')), 1, 'Bob puede actualizar notas de un documento compartido');
select tests.is(tests.affected(format(
  $$delete from public.documents where id = %L$$,
  :'doc_shared')), 0, 'un member no puede borrar el documento compartido de otro');
reset role;

-- ── Alice (owner de H1) NO ve ni puede borrar el documento privado de Bob ──
select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
select tests.is((select count(*)::int from public.documents), 1,
  'ni siquiera la owner del hogar ve el documento privado de Bob');
select tests.is(tests.affected(format(
  $$delete from public.documents where id = %L$$,
  :'doc_bob_priv')), 0, 'la owner no puede borrar un documento privado de otro miembro');
reset role;

-- ── Bob sí puede pasar su documento privado a compartido o borrarlo ──
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
select tests.is(tests.affected(format(
  $$delete from public.documents where id = %L$$,
  :'doc_bob_priv')), 1, 'el autor sí puede borrar su documento privado');
reset role;

-- ── Dave (H2) no ve nada de H1 ──
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.documents where household_id = :'h1'), 0,
  'Dave no ve documentos de otro hogar');
select tests.is(tests.affected(format($$delete from public.documents where id = %L$$, :'doc_shared')), 0,
  'Dave no puede borrar documentos de otro hogar');
reset role;

rollback;
