-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0007 · Compras: listas, productos, catálogo y tarjetas
--
-- Listas colaborativas en tiempo real (Realtime en shopping_items).
-- Catálogo por hogar alimentado al marcar productos como comprados
-- (frecuentes, último precio). Importes con numeric exacto.
-- ─────────────────────────────────────────────────────────────────────────

create table public.shopping_lists (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  name         text not null check (char_length(btrim(name)) between 1 and 60),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (id, household_id)
);

create index shopping_lists_household_idx on public.shopping_lists (household_id);

create table public.shopping_items (
  id              uuid primary key default gen_random_uuid(),
  household_id    uuid not null,
  list_id         uuid not null,
  name            text not null check (char_length(btrim(name)) between 1 and 80),
  quantity        numeric(10, 3) check (quantity is null or quantity > 0),
  unit            text check (unit is null or char_length(unit) <= 12),
  category        text not null default 'other' check (char_length(category) <= 30),
  note            text check (note is null or char_length(note) <= 140),
  estimated_price numeric(12, 2) check (estimated_price is null or estimated_price >= 0),
  is_checked      boolean not null default false,
  checked_by      uuid references public.profiles (id) on delete set null,
  checked_at      timestamptz,
  created_by      uuid references public.profiles (id) on delete set null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  foreign key (list_id, household_id)
    references public.shopping_lists (id, household_id) on delete cascade
);

create index shopping_items_list_idx on public.shopping_items (list_id);
create index shopping_items_household_idx on public.shopping_items (household_id);

create table public.products (
  id             uuid primary key default gen_random_uuid(),
  household_id   uuid not null references public.households (id) on delete cascade,
  name           text not null check (char_length(btrim(name)) between 1 and 80),
  category       text not null default 'other' check (char_length(category) <= 30),
  default_unit   text check (default_unit is null or char_length(default_unit) <= 12),
  barcode        text check (barcode is null or barcode ~ '^[0-9A-Za-z-]{4,32}$'),
  last_price     numeric(12, 2) check (last_price is null or last_price >= 0),
  times_bought   integer not null default 0 check (times_bought >= 0),
  last_bought_at timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create unique index products_household_name_idx
  on public.products (household_id, lower(btrim(name)));
create index products_frequent_idx
  on public.products (household_id, times_bought desc);

create table public.loyalty_cards (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  store        text not null check (char_length(btrim(store)) between 1 and 60),
  card_number  text not null check (char_length(btrim(card_number)) between 1 and 64),
  holder_name  text check (holder_name is null or char_length(holder_name) <= 60),
  created_by   uuid references public.profiles (id) on delete set null,
  created_at   timestamptz not null default now()
);

create index loyalty_cards_household_idx on public.loyalty_cards (household_id);

create trigger shopping_lists_set_updated_at before update on public.shopping_lists
  for each row execute function private.set_updated_at();
create trigger shopping_items_set_updated_at before update on public.shopping_items
  for each row execute function private.set_updated_at();
create trigger products_set_updated_at before update on public.products
  for each row execute function private.set_updated_at();

-- Autoría y marca de comprado las fija el servidor.
create or replace function private.stamp_shopping_item()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := (select auth.uid());
  end if;
  if new.is_checked and (tg_op = 'INSERT' or not old.is_checked) then
    new.checked_by := (select auth.uid());
    new.checked_at := now();
  elsif not new.is_checked then
    new.checked_by := null;
    new.checked_at := null;
  end if;
  return new;
end;
$$;

revoke all on function private.stamp_shopping_item() from public;

create trigger shopping_items_stamp
  before insert or update on public.shopping_items
  for each row execute function private.stamp_shopping_item();

-- Al marcar como comprado: actualiza el catálogo del hogar.
create or replace function private.record_product_purchase()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.is_checked and (tg_op = 'INSERT' or not old.is_checked) then
    insert into public.products (household_id, name, category, default_unit,
                                 last_price, times_bought, last_bought_at)
    values (new.household_id, btrim(new.name), new.category, new.unit,
            new.estimated_price, 1, now())
    on conflict (household_id, lower(btrim(name))) do update
      set times_bought   = public.products.times_bought + 1,
          last_bought_at = now(),
          category       = excluded.category,
          default_unit   = coalesce(excluded.default_unit, public.products.default_unit),
          last_price     = coalesce(excluded.last_price, public.products.last_price);
  end if;
  return null;
end;
$$;

revoke all on function private.record_product_purchase() from public;

create trigger shopping_items_record_purchase
  after insert or update of is_checked on public.shopping_items
  for each row execute function private.record_product_purchase();

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.shopping_lists enable row level security;
alter table public.shopping_items enable row level security;
alter table public.products enable row level security;
alter table public.loyalty_cards enable row level security;

revoke all on table public.shopping_lists from anon, authenticated;
revoke all on table public.shopping_items from anon, authenticated;
revoke all on table public.products from anon, authenticated;
revoke all on table public.loyalty_cards from anon, authenticated;

grant select, insert, delete on table public.shopping_lists to authenticated;
grant update (name) on table public.shopping_lists to authenticated;

grant select, insert, delete on table public.shopping_items to authenticated;
grant update (name, quantity, unit, category, note, estimated_price, is_checked)
  on table public.shopping_items to authenticated;

grant select, insert, delete on table public.products to authenticated;
grant update (name, category, default_unit, barcode, last_price)
  on table public.products to authenticated;

grant select, insert, delete on table public.loyalty_cards to authenticated;
grant update (store, card_number, holder_name) on table public.loyalty_cards to authenticated;

create policy "shopping_lists: integrantes del hogar"
  on public.shopping_lists for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "shopping_items: integrantes del hogar"
  on public.shopping_items for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "products: integrantes del hogar"
  on public.products for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "loyalty_cards: integrantes del hogar"
  on public.loyalty_cards for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

-- Tiempo real para listas colaborativas (RLS también filtra los eventos).
alter publication supabase_realtime add table public.shopping_items;
