-- Compras: aislamiento, integridad, autoría, catálogo y Realtime.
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
insert into public.shopping_lists (id, household_id, name) values
  ('00000000-0000-0000-0000-0000000005a1', :'h1', 'Súper'),
  ('00000000-0000-0000-0000-0000000005b2', :'h2', 'Súper de Dave');
\set list1 '00000000-0000-0000-0000-0000000005a1'
\set list2 '00000000-0000-0000-0000-0000000005b2'

select tests.ok(exists (
  select 1 from pg_publication_tables
  where pubname = 'supabase_realtime' and tablename = 'shopping_items'),
  'shopping_items está publicada en Realtime');

set local role anon;
select tests.throws('select * from public.shopping_items', '42501', 'anon no puede leer compras');
reset role;

-- ── Bob añade y marca productos ──
select set_config('request.jwt.claim.sub', :'bob', true);
set local role authenticated;
insert into public.shopping_items (id, household_id, list_id, name, quantity, unit, category, estimated_price)
values ('00000000-0000-0000-0000-0000000006a1', :'h1', :'list1', 'Leche', 2, 'l', 'dairy', 85.50);
\set milk '00000000-0000-0000-0000-0000000006a1'
select tests.is((select created_by from public.shopping_items where id = :'milk'), :'bob'::uuid,
  'la autoría la fija el servidor');
select tests.throws(format(
  $$insert into public.shopping_items (household_id, list_id, name) values (%L, %L, 'x')$$, :'h1', :'list2'),
  '23503', 'no se puede usar una lista de otro hogar');
select tests.throws(format(
  $$insert into public.shopping_items (household_id, list_id, name, estimated_price) values (%L, %L, 'x', -1)$$, :'h1', :'list1'),
  '23514', 'el precio no puede ser negativo');
select tests.throws(format(
  $$insert into public.shopping_items (household_id, list_id, name, quantity) values (%L, %L, 'x', 0)$$, :'h1', :'list1'),
  '23514', 'la cantidad debe ser positiva');
select tests.throws(format(
  $$update public.shopping_items set created_by = %L where id = %L$$, :'alice', :'milk'),
  '42501', 'no se puede falsear la autoría');

update public.shopping_items set is_checked = true where id = :'milk';
select tests.is((select checked_by from public.shopping_items where id = :'milk'), :'bob'::uuid,
  'marcar registra quién lo compró');
select tests.is((select times_bought from public.products where household_id = :'h1' and name = 'Leche'), 1,
  'comprar alimenta el catálogo del hogar');
select tests.is((select last_price from public.products where household_id = :'h1' and name = 'Leche'), 85.50::numeric,
  'el catálogo guarda el último precio exacto');

-- Desmarcar y volver a marcar suma otra compra (sin duplicar el producto).
update public.shopping_items set is_checked = false where id = :'milk';
select tests.ok((select checked_at is null from public.shopping_items where id = :'milk'),
  'desmarcar limpia la marca de compra');
insert into public.shopping_items (household_id, list_id, name, is_checked)
values (:'h1', :'list1', '  leche ', true);
select tests.is((select times_bought from public.products where household_id = :'h1' and lower(name) = 'leche'), 2,
  'el catálogo no duplica por mayúsculas o espacios');
select tests.is((select last_price from public.products where household_id = :'h1' and lower(name) = 'leche'), 85.50::numeric,
  'sin precio nuevo se conserva el último conocido');
insert into public.loyalty_cards (household_id, store, card_number) values (:'h1', 'Súper', '1234-5678');
select tests.is((select count(*)::int from public.loyalty_cards), 1, 'un integrante guarda tarjetas de fidelidad');
reset role;

-- ── Dave (otro hogar) ──
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.shopping_items where household_id = :'h1'), 0,
  'otro hogar no ve los productos de la lista');
select tests.is((select count(*)::int from public.products where household_id = :'h1'), 0,
  'otro hogar no ve el catálogo');
select tests.is((select count(*)::int from public.loyalty_cards where household_id = :'h1'), 0,
  'otro hogar no ve las tarjetas');
select tests.is(tests.affected(format('update public.shopping_items set is_checked = true where list_id = %L', :'list1')), 0,
  'otro hogar no puede marcar productos');
select tests.throws(format(
  $$insert into public.shopping_items (household_id, list_id, name) values (%L, %L, 'x')$$, :'h1', :'list1'),
  '42501', 'otro hogar no puede añadir productos');
reset role;

delete from public.shopping_lists where id = :'list1';
select tests.is((select count(*)::int from public.shopping_items where list_id = :'list1'), 0,
  'borrar la lista borra sus productos');

rollback;
