-- Cocina: aislamiento, integridad entre hogares, menú y despensa.
begin;

select tests.create_user('alice@example.test', 'Alice') as alice \gset
select tests.create_user('dave@example.test', 'Dave') as dave \gset

insert into public.households (id, name, currency_code, time_zone) values
  ('00000000-0000-0000-0000-0000000000a1', 'Casa 1', 'EUR', 'UTC'),
  ('00000000-0000-0000-0000-0000000000b2', 'Casa 2', 'EUR', 'UTC');
insert into public.household_members (household_id, user_id, role) values
  ('00000000-0000-0000-0000-0000000000a1', :'alice', 'owner'),
  ('00000000-0000-0000-0000-0000000000b2', :'dave', 'owner');
\set h1 '00000000-0000-0000-0000-0000000000a1'
\set h2 '00000000-0000-0000-0000-0000000000b2'
\set recipe '00000000-0000-0000-0000-00000000f001'
\set dave_recipe '00000000-0000-0000-0000-00000000f002'

insert into public.recipes (id, household_id, title) values (:'dave_recipe', :'h2', 'Receta de Dave');

set local role anon;
select tests.throws('select * from public.recipes', '42501', 'anon no puede leer recetas');
select tests.throws('select * from public.pantry_items', '42501', 'anon no puede leer la despensa');
reset role;

select set_config('request.jwt.claim.sub', :'alice', true);
set local role authenticated;
insert into public.recipes (id, household_id, title, servings, prep_minutes)
values (:'recipe', :'h1', 'Tortilla de patatas', 4, 40);
select tests.is((select created_by from public.recipes where id = :'recipe'), :'alice'::uuid,
  'la autoría la fija el servidor');
insert into public.recipe_ingredients (household_id, recipe_id, position, name, quantity, unit) values
  (:'h1', :'recipe', 0, 'Huevos', 6, null),
  (:'h1', :'recipe', 1, 'Patatas', 500, 'g');
insert into public.recipe_steps (household_id, recipe_id, position, body)
values (:'h1', :'recipe', 0, 'Pelar y freír las patatas.');
select tests.is((select count(*)::int from public.recipes), 1, 'Alice solo ve las recetas de su hogar');
select tests.throws(format(
  $$insert into public.recipe_ingredients (household_id, recipe_id, name) values (%L, %L, 'Intruso')$$,
  :'h1', :'dave_recipe'), '23503', 'no se añaden ingredientes a recetas de otro hogar');
select tests.throws(format(
  $$insert into public.recipe_ingredients (household_id, recipe_id, name, quantity) values (%L, %L, 'Sal', 0)$$,
  :'h1', :'recipe'), '23514', 'la cantidad de un ingrediente debe ser positiva');
select tests.throws(format(
  $$insert into public.recipes (id, household_id, title, servings) values (gen_random_uuid(), %L, 'x', 0)$$,
  :'h1'), '23514', 'las raciones van de 1 a 50');
select tests.throws(format(
  $$insert into public.recipes (id, household_id, title) values (gen_random_uuid(), %L, 'Intrusa')$$,
  :'h2'), '42501', 'no se crean recetas en otro hogar');

-- Menú semanal: una comida por hueco, con receta o texto libre.
insert into public.meal_plan_entries (id, household_id, plan_date, meal, recipe_id)
values (gen_random_uuid(), :'h1', '2026-11-24', 'dinner', :'recipe');
insert into public.meal_plan_entries (id, household_id, plan_date, meal, title)
values (gen_random_uuid(), :'h1', '2026-11-24', 'lunch', 'Sobras');
select tests.throws(format(
  $$insert into public.meal_plan_entries (id, household_id, plan_date, meal, title) values (gen_random_uuid(), %L, '2026-11-24', 'dinner', 'Pizza')$$,
  :'h1'), '23505', 'un solo plato por día y comida');
select tests.throws(format(
  $$insert into public.meal_plan_entries (id, household_id, plan_date, meal) values (gen_random_uuid(), %L, '2026-11-25', 'dinner')$$,
  :'h1'), '23514', 'el hueco necesita receta o texto');
select tests.throws(format(
  $$insert into public.meal_plan_entries (id, household_id, plan_date, meal, recipe_id) values (gen_random_uuid(), %L, '2026-11-25', 'dinner', %L)$$,
  :'h1', :'dave_recipe'), '23503', 'no se planifican recetas de otro hogar');

-- Despensa.
insert into public.pantry_items (id, household_id, name, quantity, unit, location, expires_on, low_threshold)
values ('00000000-0000-0000-0000-00000000a001', :'h1', 'Leche', 1, 'l', 'fridge', '2026-11-26', 1);
select tests.throws(format(
  $$insert into public.pantry_items (id, household_id, name, quantity) values (gen_random_uuid(), %L, 'Arroz', -1)$$,
  :'h1'), '23514', 'la cantidad no puede ser negativa');
select tests.throws(format(
  $$insert into public.pantry_items (id, household_id, name, location) values (gen_random_uuid(), %L, 'Arroz', 'garaje')$$,
  :'h1'), '23514', 'ubicación no admitida');
select tests.is(tests.affected(
  $$update public.pantry_items set quantity = 0 where name = 'Leche'$$), 1,
  'un integrante actualiza la despensa');
reset role;

-- Dave no ve nada de H1.
select set_config('request.jwt.claim.sub', :'dave', true);
set local role authenticated;
select tests.is((select count(*)::int from public.recipe_ingredients), 0, 'Dave no ve ingredientes de otro hogar');
select tests.is((select count(*)::int from public.meal_plan_entries), 0, 'Dave no ve el menú de otro hogar');
select tests.is((select count(*)::int from public.pantry_items), 0, 'Dave no ve la despensa de otro hogar');
select tests.is(tests.affected(format($$delete from public.recipes where id = %L$$, :'recipe')), 0,
  'Dave no puede borrar recetas de otro hogar');
reset role;

-- Borrar una receta borra ingredientes, pasos y su lugar en el menú.
delete from public.recipes where id = :'recipe';
select tests.is((select count(*)::int from public.recipe_ingredients where recipe_id = :'recipe'), 0,
  'borrar la receta borra sus ingredientes');
select tests.is((select count(*)::int from public.meal_plan_entries where household_id = :'h1'), 1,
  'y la quita del menú (queda el plato de texto libre)');

rollback;
