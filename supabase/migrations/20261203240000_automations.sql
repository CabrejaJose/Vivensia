-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0015 · Automatizaciones: reglas entre módulos y registro
--
-- Conecta módulos del hogar sin acoplarlos:
--   - cleaning_to_points: completar limpieza suma puntos (deshacer los quita)
--   - maintenance_to_points: registrar revisión suma puntos (deshacer los quita)
--   - maintenance_to_calendar: nueva revisión crea recordatorio en Agenda
--   - pantry_low_to_shopping: botón rápido de reposición automática
-- Aislamiento por hogar con RLS. Ids de ejecución generados en el cliente.
-- ─────────────────────────────────────────────────────────────────────────

create table public.household_automation_rules (
  household_id uuid not null references public.households (id) on delete cascade,
  rule_key     text not null
    check (rule_key in (
      'cleaning_to_points',
      'maintenance_to_points',
      'maintenance_to_calendar',
      'pantry_low_to_shopping'
    )),
  enabled      boolean not null default true,
  updated_at   timestamptz not null default now(),
  primary key (household_id, rule_key)
);

create trigger household_automation_rules_set_updated_at
  before update on public.household_automation_rules
  for each row execute function private.set_updated_at();

create table public.automation_runs (
  id             uuid primary key,
  household_id   uuid not null references public.households (id) on delete cascade,
  rule_key       text not null
    check (rule_key in (
      'cleaning_to_points',
      'maintenance_to_points',
      'maintenance_to_calendar',
      'pantry_low_to_shopping'
    )),
  summary        text not null check (char_length(btrim(summary)) between 1 and 160),
  source_ref_id  text check (source_ref_id is null or char_length(source_ref_id) <= 80),
  target_ref_id  text check (target_ref_id is null or char_length(target_ref_id) <= 80),
  triggered_by   uuid references public.profiles (id) on delete set null,
  created_at     timestamptz not null default now()
);

create index automation_runs_household_idx
  on public.automation_runs (household_id, created_at desc);

create or replace function private.stamp_automation_run()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.triggered_by := (select auth.uid());
  return new;
end;
$$;

revoke all on function private.stamp_automation_run() from public;

create trigger automation_runs_stamp
  before insert on public.automation_runs
  for each row execute function private.stamp_automation_run();

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.household_automation_rules enable row level security;
alter table public.automation_runs enable row level security;

revoke all on table public.household_automation_rules from anon, authenticated;
revoke all on table public.automation_runs from anon, authenticated;

grant select, insert on table public.household_automation_rules to authenticated;
grant update (enabled) on table public.household_automation_rules to authenticated;

grant select, insert, delete on table public.automation_runs to authenticated;

create policy "household_automation_rules: integrantes del hogar"
  on public.household_automation_rules for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "automation_runs: ver los de mi hogar"
  on public.automation_runs for select to authenticated
  using (private.is_household_member(household_id));

create policy "automation_runs: registrar en mi hogar"
  on public.automation_runs for insert to authenticated
  with check (private.is_household_member(household_id));

create policy "automation_runs: deshacer los míos o si gestiono el hogar"
  on public.automation_runs for delete to authenticated
  using (
    private.is_household_member(household_id)
    and (
      triggered_by = (select auth.uid())
      or private.household_role_of(household_id) in ('owner', 'admin')
    )
  );
