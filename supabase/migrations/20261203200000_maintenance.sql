-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0011 · Mantenimiento: equipos, revisiones y garantías
--
-- Colaborativo por hogar. Integridad entre hogares con claves foráneas
-- compuestas. El coste de una revisión es dinero: `numeric(12, 2)` en la
-- moneda del hogar (nunca `double`). La última vez que se hizo una revisión
-- la mantiene el servidor a partir del historial (deshacer = borrar el
-- registro). Ids generados en el cliente (idempotentes).
-- ─────────────────────────────────────────────────────────────────────────

create table public.home_assets (
  id             uuid primary key,
  household_id   uuid not null references public.households (id) on delete cascade,
  name           text not null check (char_length(btrim(name)) between 1 and 80),
  category       text not null default 'other'
    check (category in ('appliance', 'vehicle', 'electronics', 'home', 'other')),
  brand          text check (brand is null or char_length(brand) <= 60),
  model          text check (model is null or char_length(model) <= 60),
  purchased_on   date,
  warranty_until date,
  notes          text check (notes is null or char_length(notes) <= 500),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (id, household_id),
  check (warranty_until is null or purchased_on is null or warranty_until >= purchased_on)
);

create index home_assets_household_idx on public.home_assets (household_id);

create table public.maintenance_tasks (
  id              uuid primary key,
  household_id    uuid not null references public.households (id) on delete cascade,
  -- Opcional: una revisión puede no estar ligada a un equipo ("Limpiar canalones").
  asset_id        uuid,
  title           text not null check (char_length(btrim(title)) between 1 and 120),
  -- null = revisión única; si no, se repite cada N meses.
  interval_months smallint check (interval_months is null or interval_months between 1 and 120),
  first_due_on    date not null,
  -- Lo mantiene el servidor a partir de `maintenance_logs`.
  last_done_on    date,
  notes           text check (notes is null or char_length(notes) <= 500),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  unique (id, household_id),
  foreign key (asset_id, household_id)
    references public.home_assets (id, household_id) on delete cascade
);

create index maintenance_tasks_household_idx on public.maintenance_tasks (household_id);
create index maintenance_tasks_asset_idx on public.maintenance_tasks (asset_id);

create table public.maintenance_logs (
  id           uuid primary key,
  household_id uuid not null,
  task_id      uuid not null,
  done_on      date not null,
  cost         numeric(12, 2) check (cost is null or cost >= 0),
  note         text check (note is null or char_length(note) <= 200),
  done_by      uuid references public.profiles (id) on delete set null,
  created_at   timestamptz not null default now(),
  foreign key (task_id, household_id)
    references public.maintenance_tasks (id, household_id) on delete cascade
);

create index maintenance_logs_task_idx on public.maintenance_logs (task_id, done_on desc);
create index maintenance_logs_household_idx on public.maintenance_logs (household_id, done_on desc);

create trigger home_assets_set_updated_at before update on public.home_assets
  for each row execute function private.set_updated_at();
create trigger maintenance_tasks_set_updated_at before update on public.maintenance_tasks
  for each row execute function private.set_updated_at();

-- Quién hizo la revisión lo fija el servidor.
create or replace function private.stamp_maintenance_log()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.done_by := (select auth.uid());
  return new;
end;
$$;

revoke all on function private.stamp_maintenance_log() from public;

create trigger maintenance_logs_stamp
  before insert on public.maintenance_logs
  for each row execute function private.stamp_maintenance_log();

-- Registrar o deshacer una revisión recalcula la última vez que se hizo.
create or replace function private.sync_maintenance_last_done()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_task uuid := coalesce(new.task_id, old.task_id);
begin
  update public.maintenance_tasks t
     set last_done_on = (
       select max(l.done_on) from public.maintenance_logs l where l.task_id = v_task
     )
   where t.id = v_task;
  return null;
end;
$$;

revoke all on function private.sync_maintenance_last_done() from public;

create trigger maintenance_logs_sync
  after insert or delete on public.maintenance_logs
  for each row execute function private.sync_maintenance_last_done();

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.home_assets enable row level security;
alter table public.maintenance_tasks enable row level security;
alter table public.maintenance_logs enable row level security;

revoke all on table public.home_assets from anon, authenticated;
revoke all on table public.maintenance_tasks from anon, authenticated;
revoke all on table public.maintenance_logs from anon, authenticated;

grant select, insert, delete on table public.home_assets to authenticated;
grant update (name, category, brand, model, purchased_on, warranty_until, notes)
  on table public.home_assets to authenticated;

grant select, insert, delete on table public.maintenance_tasks to authenticated;
-- `last_done_on` no se puede escribir: solo lo cambia el historial.
grant update (asset_id, title, interval_months, first_due_on, notes)
  on table public.maintenance_tasks to authenticated;

grant select, insert, delete on table public.maintenance_logs to authenticated;

create policy "home_assets: integrantes del hogar"
  on public.home_assets for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "maintenance_tasks: integrantes del hogar"
  on public.maintenance_tasks for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "maintenance_logs: ver los de mi hogar"
  on public.maintenance_logs for select to authenticated
  using (private.is_household_member(household_id));

create policy "maintenance_logs: registrar en mi hogar"
  on public.maintenance_logs for insert to authenticated
  with check (private.is_household_member(household_id));

create policy "maintenance_logs: deshacer los míos o si gestiono el hogar"
  on public.maintenance_logs for delete to authenticated
  using (
    private.is_household_member(household_id)
    and (
      done_by = (select auth.uid())
      or private.household_role_of(household_id) in ('owner', 'admin')
    )
  );
