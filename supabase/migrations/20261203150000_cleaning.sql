-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0006 · Limpieza: habitaciones, tareas y completados
--
-- Colaborativo: cualquier integrante gestiona habitaciones y tareas de su
-- hogar. Integridad entre hogares con claves foráneas compuestas.
-- Los completados usan id generado en el cliente (idempotentes).
-- ─────────────────────────────────────────────────────────────────────────

create table public.rooms (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  name         text not null check (char_length(btrim(name)) between 1 and 60),
  icon         text check (icon is null or char_length(icon) <= 40),
  sort_order   integer not null default 0,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (id, household_id)
);

create index rooms_household_idx on public.rooms (household_id);

create table public.cleaning_tasks (
  id                uuid primary key default gen_random_uuid(),
  household_id      uuid not null references public.households (id) on delete cascade,
  room_id           uuid not null,
  name              text not null check (char_length(btrim(name)) between 1 and 80),
  frequency_days    integer not null check (frequency_days between 1 and 365),
  effort            smallint not null default 2 check (effort between 1 and 3),
  assignee_id       uuid references public.profiles (id) on delete set null,
  rotate_assignee   boolean not null default false,
  last_completed_at timestamptz,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  unique (id, household_id),
  foreign key (room_id, household_id)
    references public.rooms (id, household_id) on delete cascade
);

create index cleaning_tasks_household_idx on public.cleaning_tasks (household_id);
create index cleaning_tasks_room_idx on public.cleaning_tasks (room_id);

create table public.task_completions (
  id           uuid primary key,
  household_id uuid not null,
  task_id      uuid not null,
  completed_by uuid references public.profiles (id) on delete set null,
  completed_at timestamptz not null default now(),
  note         text check (note is null or char_length(note) <= 200),
  foreign key (task_id, household_id)
    references public.cleaning_tasks (id, household_id) on delete cascade
);

create index task_completions_household_idx
  on public.task_completions (household_id, completed_at desc);
create index task_completions_task_idx on public.task_completions (task_id);

create trigger rooms_set_updated_at before update on public.rooms
  for each row execute function private.set_updated_at();
create trigger cleaning_tasks_set_updated_at before update on public.cleaning_tasks
  for each row execute function private.set_updated_at();

-- El responsable debe ser integrante del hogar.
create or replace function private.validate_task_assignee()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.assignee_id is not null and not exists (
    select 1 from public.household_members m
    where m.household_id = new.household_id and m.user_id = new.assignee_id
  ) then
    raise exception 'assignee_not_member' using errcode = '23514';
  end if;
  return new;
end;
$$;

revoke all on function private.validate_task_assignee() from public;

create trigger cleaning_tasks_validate_assignee
  before insert or update of assignee_id, household_id on public.cleaning_tasks
  for each row execute function private.validate_task_assignee();

-- Al completar: actualiza la última limpieza y rota el responsable.
create or replace function private.apply_task_completion()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_task public.cleaning_tasks;
  v_next uuid;
begin
  select * into v_task from public.cleaning_tasks where id = new.task_id for update;

  if v_task.last_completed_at is null or new.completed_at > v_task.last_completed_at then
    update public.cleaning_tasks
       set last_completed_at = new.completed_at
     where id = new.task_id;
  end if;

  if v_task.rotate_assignee then
    -- Siguiente integrante por antigüedad (circular).
    select m.user_id into v_next
    from public.household_members m
    where m.household_id = v_task.household_id
      and (m.joined_at, m.user_id) > (
        select m2.joined_at, m2.user_id from public.household_members m2
        where m2.household_id = v_task.household_id
          and m2.user_id = coalesce(v_task.assignee_id, new.completed_by)
      )
    order by m.joined_at, m.user_id
    limit 1;

    if v_next is null then
      select m.user_id into v_next
      from public.household_members m
      where m.household_id = v_task.household_id
      order by m.joined_at, m.user_id
      limit 1;
    end if;

    update public.cleaning_tasks set assignee_id = v_next where id = new.task_id;
  end if;

  return null;
end;
$$;

revoke all on function private.apply_task_completion() from public;

create trigger task_completions_apply
  after insert on public.task_completions
  for each row execute function private.apply_task_completion();

-- Deshacer un completado recalcula la última limpieza.
create or replace function private.revert_task_completion()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.cleaning_tasks t
     set last_completed_at = (
       select max(c.completed_at) from public.task_completions c where c.task_id = old.task_id
     )
   where t.id = old.task_id;
  return null;
end;
$$;

revoke all on function private.revert_task_completion() from public;

create trigger task_completions_revert
  after delete on public.task_completions
  for each row execute function private.revert_task_completion();

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.rooms enable row level security;
alter table public.cleaning_tasks enable row level security;
alter table public.task_completions enable row level security;

revoke all on table public.rooms from anon, authenticated;
revoke all on table public.cleaning_tasks from anon, authenticated;
revoke all on table public.task_completions from anon, authenticated;

grant select, insert, delete on table public.rooms to authenticated;
grant update (name, icon, sort_order) on table public.rooms to authenticated;

grant select, insert, delete on table public.cleaning_tasks to authenticated;
grant update (room_id, name, frequency_days, effort, assignee_id, rotate_assignee)
  on table public.cleaning_tasks to authenticated;

grant select, insert, delete on table public.task_completions to authenticated;

create policy "rooms: integrantes del hogar"
  on public.rooms for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "cleaning_tasks: integrantes del hogar"
  on public.cleaning_tasks for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "task_completions: ver las de mi hogar"
  on public.task_completions for select to authenticated
  using (private.is_household_member(household_id));

create policy "task_completions: registrar en mi nombre"
  on public.task_completions for insert to authenticated
  with check (
    private.is_household_member(household_id)
    and completed_by = (select auth.uid())
  );

create policy "task_completions: deshacer las mías o si gestiono el hogar"
  on public.task_completions for delete to authenticated
  using (
    completed_by = (select auth.uid())
    or private.household_role_of(household_id) in ('owner', 'admin')
  );
