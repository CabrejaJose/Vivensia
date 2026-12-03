-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0008 · Finanzas
--
-- Cuentas compartidas (visibles para todo el hogar) y personales (solo su
-- dueño, incluidos sus movimientos). Importes numeric(14,2) > 0.
-- Categorías del sistema por clave (la app las traduce) + propias.
-- División de gastos solo en cuentas compartidas.
-- ─────────────────────────────────────────────────────────────────────────

create table public.finance_accounts (
  id              uuid primary key default gen_random_uuid(),
  household_id    uuid not null references public.households (id) on delete cascade,
  name            text not null check (char_length(btrim(name)) between 1 and 60),
  kind            text not null default 'bank'
                    check (kind in ('cash', 'bank', 'card', 'savings', 'other')),
  visibility      text not null default 'shared' check (visibility in ('shared', 'personal')),
  owner_id        uuid not null references public.profiles (id) on delete cascade,
  currency_code   char(3) not null check (currency_code ~ '^[A-Z]{3}$'),
  opening_balance numeric(14, 2) not null default 0,
  archived        boolean not null default false,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  unique (id, household_id)
);

create index finance_accounts_household_idx on public.finance_accounts (household_id);

create table public.finance_categories (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  kind         text not null check (kind in ('expense', 'income')),
  system_key   text check (system_key is null or system_key ~ '^[a-z_]{2,30}$'),
  name         text check (name is null or char_length(btrim(name)) between 1 and 40),
  icon         text check (icon is null or char_length(icon) <= 40),
  created_at   timestamptz not null default now(),
  check (system_key is not null or name is not null),
  unique (id, household_id)
);

create unique index finance_categories_system_idx
  on public.finance_categories (household_id, system_key) where system_key is not null;
create unique index finance_categories_name_idx
  on public.finance_categories (household_id, kind, lower(btrim(name))) where name is not null;

create table public.finance_transactions (
  id           uuid primary key,
  household_id uuid not null,
  account_id   uuid not null,
  category_id  uuid,
  kind         text not null check (kind in ('expense', 'income', 'settlement')),
  amount       numeric(14, 2) not null check (amount > 0),
  occurred_on  date not null default current_date,
  note         text check (note is null or char_length(note) <= 140),
  paid_by      uuid references public.profiles (id) on delete set null,
  created_by   uuid references public.profiles (id) on delete set null,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (id, household_id),
  foreign key (account_id, household_id)
    references public.finance_accounts (id, household_id) on delete cascade,
  foreign key (category_id, household_id)
    references public.finance_categories (id, household_id)
);

create index finance_transactions_account_idx on public.finance_transactions (account_id);
create index finance_transactions_household_date_idx
  on public.finance_transactions (household_id, occurred_on desc);

create table public.finance_splits (
  transaction_id uuid not null,
  household_id   uuid not null,
  user_id        uuid not null references public.profiles (id) on delete cascade,
  amount         numeric(14, 2) not null check (amount >= 0),
  primary key (transaction_id, user_id),
  foreign key (transaction_id, household_id)
    references public.finance_transactions (id, household_id) on delete cascade
);

create table public.finance_budgets (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null,
  category_id  uuid not null,
  month        date not null check (extract(day from month) = 1),
  amount       numeric(14, 2) not null check (amount > 0),
  created_at   timestamptz not null default now(),
  unique (category_id, month),
  foreign key (category_id, household_id)
    references public.finance_categories (id, household_id) on delete cascade
);

create table public.finance_recurring (
  id              uuid primary key default gen_random_uuid(),
  household_id    uuid not null,
  account_id      uuid not null,
  category_id     uuid,
  name            text not null check (char_length(btrim(name)) between 1 and 60),
  amount          numeric(14, 2) not null check (amount > 0),
  frequency       text not null check (frequency in ('weekly', 'monthly', 'yearly')),
  next_due_on     date not null,
  is_subscription boolean not null default false,
  active          boolean not null default true,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  foreign key (account_id, household_id)
    references public.finance_accounts (id, household_id) on delete cascade,
  foreign key (category_id, household_id)
    references public.finance_categories (id, household_id)
);

create trigger finance_accounts_set_updated_at before update on public.finance_accounts
  for each row execute function private.set_updated_at();
create trigger finance_transactions_set_updated_at before update on public.finance_transactions
  for each row execute function private.set_updated_at();
create trigger finance_recurring_set_updated_at before update on public.finance_recurring
  for each row execute function private.set_updated_at();

-- ── Funciones de visibilidad ─────────────────────────────────────────────

create or replace function private.can_see_account(p_account_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.finance_accounts a
    where a.id = p_account_id
      and private.is_household_member(a.household_id)
      and (a.visibility = 'shared' or a.owner_id = (select auth.uid()))
  );
$$;

create or replace function private.can_see_transaction(p_transaction_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.finance_transactions t
    where t.id = p_transaction_id and private.can_see_account(t.account_id)
  );
$$;

revoke all on function private.can_see_account(uuid) from public;
revoke all on function private.can_see_transaction(uuid) from public;
grant execute on function private.can_see_account(uuid) to authenticated;
grant execute on function private.can_see_transaction(uuid) to authenticated;

-- ── Reglas de integridad ─────────────────────────────────────────────────

create or replace function private.stamp_transaction()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := (select auth.uid());
    new.paid_by := coalesce(new.paid_by, (select auth.uid()));
  end if;
  return new;
end;
$$;

revoke all on function private.stamp_transaction() from public;

create trigger finance_transactions_stamp
  before insert on public.finance_transactions
  for each row execute function private.stamp_transaction();

-- Solo se divide en cuentas compartidas y entre integrantes del hogar.
create or replace function private.validate_split()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.finance_transactions t
    join public.finance_accounts a on a.id = t.account_id
    where t.id = new.transaction_id and a.visibility = 'shared'
  ) then
    raise exception 'split_requires_shared_account' using errcode = '23514';
  end if;
  if not exists (
    select 1 from public.household_members m
    where m.household_id = new.household_id and m.user_id = new.user_id
  ) then
    raise exception 'split_user_not_member' using errcode = '23514';
  end if;
  return new;
end;
$$;

revoke all on function private.validate_split() from public;

create trigger finance_splits_validate
  before insert or update on public.finance_splits
  for each row execute function private.validate_split();

-- Categorías del sistema al crear un hogar.
create or replace function private.create_default_finance_categories()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.finance_categories (household_id, kind, system_key)
  select new.id, c.kind, c.key
  from (values
    ('expense', 'groceries'), ('expense', 'home'), ('expense', 'utilities'),
    ('expense', 'transport'), ('expense', 'health'), ('expense', 'education'),
    ('expense', 'restaurants'), ('expense', 'leisure'), ('expense', 'shopping'),
    ('expense', 'subscriptions'), ('expense', 'other_expense'),
    ('income', 'salary'), ('income', 'other_income')
  ) as c(kind, key);
  return null;
end;
$$;

revoke all on function private.create_default_finance_categories() from public;

create trigger households_default_finance_categories
  after insert on public.households
  for each row execute function private.create_default_finance_categories();

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.finance_accounts enable row level security;
alter table public.finance_categories enable row level security;
alter table public.finance_transactions enable row level security;
alter table public.finance_splits enable row level security;
alter table public.finance_budgets enable row level security;
alter table public.finance_recurring enable row level security;

revoke all on table public.finance_accounts, public.finance_categories,
  public.finance_transactions, public.finance_splits, public.finance_budgets,
  public.finance_recurring from anon, authenticated;

grant select, insert, delete on table public.finance_accounts to authenticated;
grant update (name, kind, opening_balance, archived) on table public.finance_accounts to authenticated;
grant select, insert, delete on table public.finance_categories to authenticated;
grant update (name, icon) on table public.finance_categories to authenticated;
grant select, insert, delete on table public.finance_transactions to authenticated;
grant update (account_id, category_id, amount, occurred_on, note)
  on table public.finance_transactions to authenticated;
grant select, insert, delete on table public.finance_splits to authenticated;
grant select, insert, delete on table public.finance_budgets to authenticated;
grant update (amount) on table public.finance_budgets to authenticated;
grant select, insert, delete on table public.finance_recurring to authenticated;
grant update (account_id, category_id, name, amount, frequency, next_due_on, is_subscription, active)
  on table public.finance_recurring to authenticated;

create policy "finance_accounts: ver compartidas y mis personales"
  on public.finance_accounts for select to authenticated
  using (
    private.is_household_member(household_id)
    and (visibility = 'shared' or owner_id = (select auth.uid()))
  );

create policy "finance_accounts: crear a mi nombre"
  on public.finance_accounts for insert to authenticated
  with check (
    private.is_household_member(household_id) and owner_id = (select auth.uid())
  );

create policy "finance_accounts: editar mías o compartidas si gestiono"
  on public.finance_accounts for update to authenticated
  using (
    owner_id = (select auth.uid())
    or (visibility = 'shared' and private.household_role_of(household_id) in ('owner', 'admin'))
  );

create policy "finance_accounts: borrar mías o compartidas si gestiono"
  on public.finance_accounts for delete to authenticated
  using (
    owner_id = (select auth.uid())
    or (visibility = 'shared' and private.household_role_of(household_id) in ('owner', 'admin'))
  );

create policy "finance_categories: integrantes del hogar"
  on public.finance_categories for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id) and system_key is null);

create policy "finance_transactions: según la cuenta"
  on public.finance_transactions for all to authenticated
  using (private.can_see_account(account_id))
  with check (private.can_see_account(account_id) and private.is_household_member(household_id));

create policy "finance_splits: según el movimiento"
  on public.finance_splits for all to authenticated
  using (private.can_see_transaction(transaction_id))
  with check (private.can_see_transaction(transaction_id));

create policy "finance_budgets: integrantes del hogar"
  on public.finance_budgets for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "finance_recurring: según la cuenta"
  on public.finance_recurring for all to authenticated
  using (private.can_see_account(account_id))
  with check (private.can_see_account(account_id) and private.is_household_member(household_id));
