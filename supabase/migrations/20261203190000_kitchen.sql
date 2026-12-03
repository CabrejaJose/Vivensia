-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0010 · Cocina: recetas, menú semanal y despensa
--
-- Colaborativo por hogar. Integridad entre hogares con claves foráneas
-- compuestas. Cantidades con `numeric` (no son dinero, pero se evitan
-- errores de redondeo al sumar). Ids generados en el cliente (idempotentes).
-- ─────────────────────────────────────────────────────────────────────────

create table public.recipes (
  id           uuid primary key,
  household_id uuid not null references public.households (id) on delete cascade,
  title        text not null check (char_length(btrim(title)) between 1 and 120),
  description  text check (description is null or char_length(description) <= 500),
  servings     smallint not null default 2 check (servings between 1 and 50),
  prep_minutes integer check (prep_minutes is null or prep_minutes between 0 and 1440),
  created_by   uuid references public.profiles (id) on delete set null,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (id, household_id)
);

create index recipes_household_idx on public.recipes (household_id);

create table public.recipe_ingredients (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null,
  recipe_id    uuid not null,
  position     smallint not null default 0,
  name         text not null check (char_length(btrim(name)) between 1 and 80),
  quantity     numeric(10, 3) check (quantity is null or quantity > 0),
  unit         text check (unit is null or char_length(unit) <= 20),
  foreign key (recipe_id, household_id)
    references public.recipes (id, household_id) on delete cascade
);

create index recipe_ingredients_recipe_idx on public.recipe_ingredients (recipe_id, position);

create table public.recipe_steps (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null,
  recipe_id    uuid not null,
  position     smallint not null default 0,
  body         text not null check (char_length(btrim(body)) between 1 and 500),
  foreign key (recipe_id, household_id)
    references public.recipes (id, household_id) on delete cascade
);

create index recipe_steps_recipe_idx on public.recipe_steps (recipe_id, position);

create table public.meal_plan_entries (
  id           uuid primary key,
  household_id uuid not null references public.households (id) on delete cascade,
  plan_date    date not null,
  meal         text not null check (meal in ('breakfast', 'lunch', 'dinner')),
  recipe_id    uuid,
  title        text check (title is null or char_length(btrim(title)) between 1 and 120),
  created_at   timestamptz not null default now(),
  unique (household_id, plan_date, meal),
  check (recipe_id is not null or title is not null),
  foreign key (recipe_id, household_id)
    references public.recipes (id, household_id) on delete cascade
);

create index meal_plan_entries_household_idx on public.meal_plan_entries (household_id, plan_date);

create table public.pantry_items (
  id            uuid primary key,
  household_id  uuid not null references public.households (id) on delete cascade,
  name          text not null check (char_length(btrim(name)) between 1 and 80),
  quantity      numeric(10, 3) not null default 1 check (quantity >= 0),
  unit          text check (unit is null or char_length(unit) <= 20),
  location      text not null default 'pantry'
    check (location in ('pantry', 'fridge', 'freezer', 'other')),
  expires_on    date,
  low_threshold numeric(10, 3) check (low_threshold is null or low_threshold >= 0),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index pantry_items_household_idx on public.pantry_items (household_id);
create index pantry_items_expiry_idx on public.pantry_items (household_id, expires_on)
  where expires_on is not null;

create trigger recipes_set_updated_at before update on public.recipes
  for each row execute function private.set_updated_at();
create trigger pantry_items_set_updated_at before update on public.pantry_items
  for each row execute function private.set_updated_at();

-- La autoría de una receta la fija el servidor.
create or replace function private.stamp_recipe_author()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.created_by := (select auth.uid());
  return new;
end;
$$;

revoke all on function private.stamp_recipe_author() from public;

create trigger recipes_stamp_author
  before insert on public.recipes
  for each row execute function private.stamp_recipe_author();

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.recipes enable row level security;
alter table public.recipe_ingredients enable row level security;
alter table public.recipe_steps enable row level security;
alter table public.meal_plan_entries enable row level security;
alter table public.pantry_items enable row level security;

revoke all on table public.recipes from anon, authenticated;
revoke all on table public.recipe_ingredients from anon, authenticated;
revoke all on table public.recipe_steps from anon, authenticated;
revoke all on table public.meal_plan_entries from anon, authenticated;
revoke all on table public.pantry_items from anon, authenticated;

grant select, insert, delete on table public.recipes to authenticated;
grant update (title, description, servings, prep_minutes) on table public.recipes to authenticated;
-- Ingredientes y pasos se reemplazan (borrar + insertar) al editar.
grant select, insert, delete on table public.recipe_ingredients to authenticated;
grant select, insert, delete on table public.recipe_steps to authenticated;
grant select, insert, delete on table public.meal_plan_entries to authenticated;
grant update (recipe_id, title) on table public.meal_plan_entries to authenticated;
grant select, insert, delete on table public.pantry_items to authenticated;
grant update (name, quantity, unit, location, expires_on, low_threshold)
  on table public.pantry_items to authenticated;

create policy "recipes: integrantes del hogar"
  on public.recipes for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "recipe_ingredients: integrantes del hogar"
  on public.recipe_ingredients for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "recipe_steps: integrantes del hogar"
  on public.recipe_steps for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "meal_plan_entries: integrantes del hogar"
  on public.meal_plan_entries for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "pantry_items: integrantes del hogar"
  on public.pantry_items for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));
