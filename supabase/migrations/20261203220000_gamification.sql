-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0013 · Gamificación y carga doméstica del hogar
--
-- Puntos por actividad doméstica, reparto de carga entre integrantes y
-- compañero del hogar (meta semanal colaborativa). Aislamiento por hogar
-- con RLS. Ids generados en el cliente (idempotentes).
-- ─────────────────────────────────────────────────────────────────────────

create table public.household_companions (
  household_id uuid primary key references public.households (id) on delete cascade,
  name         text not null default 'Brote'
    check (char_length(btrim(name)) between 1 and 40),
  weekly_goal  integer not null default 100
    check (weekly_goal between 20 and 5000),
  updated_at   timestamptz not null default now()
);

create trigger household_companions_set_updated_at
  before update on public.household_companions
  for each row execute function private.set_updated_at();

create table public.household_activity_points (
  id           uuid primary key,
  household_id uuid not null references public.households (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  source       text not null default 'manual'
    check (source in ('cleaning', 'shopping', 'maintenance', 'cooking', 'manual')),
  points       integer not null check (points between 1 and 500),
  note         text check (note is null or char_length(note) <= 160),
  earned_on    date not null default current_date,
  created_at   timestamptz not null default now()
);

create index household_activity_points_household_idx
  on public.household_activity_points (household_id, earned_on desc);
create index household_activity_points_user_idx
  on public.household_activity_points (user_id);

-- Sella user_id con el usuario autenticado (o valida que sea integrante del hogar
-- si un owner/admin registra puntos por otro miembro).
create or replace function private.validate_activity_point()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if new.user_id is null then
    new.user_id := v_uid;
  elsif new.user_id <> v_uid
    and private.household_role_of(new.household_id) not in ('owner', 'admin')
  then
    raise exception 'cannot_log_for_other_member' using errcode = '42501';
  end if;

  if not exists (
    select 1 from public.household_members m
    where m.household_id = new.household_id and m.user_id = new.user_id
  ) then
    raise exception 'user_not_household_member' using errcode = '23514';
  end if;

  return new;
end;
$$;

revoke all on function private.validate_activity_point() from public;

create trigger household_activity_points_validate
  before insert on public.household_activity_points
  for each row execute function private.validate_activity_point();

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.household_companions enable row level security;
alter table public.household_activity_points enable row level security;

revoke all on table public.household_companions from anon, authenticated;
revoke all on table public.household_activity_points from anon, authenticated;

grant select, insert on table public.household_companions to authenticated;
grant update (name, weekly_goal) on table public.household_companions to authenticated;

grant select, insert, delete on table public.household_activity_points to authenticated;

create policy "household_companions: integrantes del hogar"
  on public.household_companions for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "household_activity_points: ver los de mi hogar"
  on public.household_activity_points for select to authenticated
  using (private.is_household_member(household_id));

create policy "household_activity_points: registrar en mi hogar"
  on public.household_activity_points for insert to authenticated
  with check (private.is_household_member(household_id));

create policy "household_activity_points: deshacer los míos o si gestiono el hogar"
  on public.household_activity_points for delete to authenticated
  using (
    private.is_household_member(household_id)
    and (
      user_id = (select auth.uid())
      or private.household_role_of(household_id) in ('owner', 'admin')
    )
  );
