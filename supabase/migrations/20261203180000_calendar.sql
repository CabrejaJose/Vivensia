-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0009 · Calendario familiar: eventos, asistentes y recordatorios
--
-- Colaborativo: cualquier integrante gestiona los eventos de su hogar.
-- Las horas se guardan en UTC (timestamptz); la app las muestra en la zona
-- horaria del hogar. Recurrencia simple (diaria/semanal/mensual/anual) que la
-- app expande. Los recordatorios quedan preparados para notificaciones push:
-- `private.due_event_reminders` solo lo invoca el servidor (service_role).
-- ─────────────────────────────────────────────────────────────────────────

create table public.calendar_events (
  id               uuid primary key,
  household_id     uuid not null references public.households (id) on delete cascade,
  title            text not null check (char_length(btrim(title)) between 1 and 120),
  notes            text check (notes is null or char_length(notes) <= 500),
  location         text check (location is null or char_length(location) <= 120),
  category         text not null default 'family'
    check (category in ('family', 'school', 'health', 'work', 'home', 'social', 'other')),
  starts_at        timestamptz not null,
  ends_at          timestamptz not null,
  all_day          boolean not null default false,
  recurrence       text not null default 'none'
    check (recurrence in ('none', 'daily', 'weekly', 'monthly', 'yearly')),
  recurrence_until date,
  reminder_minutes integer check (reminder_minutes is null or reminder_minutes between 0 and 10080),
  created_by       uuid references public.profiles (id) on delete set null,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  unique (id, household_id),
  check (ends_at >= starts_at),
  check (recurrence <> 'none' or recurrence_until is null)
);

create index calendar_events_household_idx on public.calendar_events (household_id, starts_at);

create table public.calendar_event_attendees (
  event_id     uuid not null,
  household_id uuid not null,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  primary key (event_id, user_id),
  foreign key (event_id, household_id)
    references public.calendar_events (id, household_id) on delete cascade
);

create index calendar_event_attendees_household_idx
  on public.calendar_event_attendees (household_id);

create trigger calendar_events_set_updated_at before update on public.calendar_events
  for each row execute function private.set_updated_at();

-- La autoría la fija el servidor.
create or replace function private.stamp_event_author()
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

revoke all on function private.stamp_event_author() from public;

create trigger calendar_events_stamp_author
  before insert on public.calendar_events
  for each row execute function private.stamp_event_author();

-- Los asistentes deben ser integrantes del hogar.
create or replace function private.validate_event_attendee()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.household_members m
    where m.household_id = new.household_id and m.user_id = new.user_id
  ) then
    raise exception 'attendee_not_member' using errcode = '23514';
  end if;
  return new;
end;
$$;

revoke all on function private.validate_event_attendee() from public;

create trigger calendar_event_attendees_validate
  before insert or update on public.calendar_event_attendees
  for each row execute function private.validate_event_attendee();

-- Recordatorios que vencen en una ventana [p_from, p_to) para enviar push.
-- Solo eventos no recurrentes o la primera aparición; la expansión completa
-- de recurrencias la hará la Edge Function de notificaciones (Fase 14).
create or replace function private.due_event_reminders(p_from timestamptz, p_to timestamptz)
returns table (event_id uuid, household_id uuid, user_id uuid, title text, starts_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select e.id, e.household_id, coalesce(a.user_id, m.user_id), e.title, e.starts_at
  from public.calendar_events e
  left join public.calendar_event_attendees a on a.event_id = e.id
  left join public.household_members m
    on m.household_id = e.household_id
   and not exists (select 1 from public.calendar_event_attendees x where x.event_id = e.id)
  where e.reminder_minutes is not null
    and e.starts_at - make_interval(mins => e.reminder_minutes) >= p_from
    and e.starts_at - make_interval(mins => e.reminder_minutes) < p_to
    and coalesce(a.user_id, m.user_id) is not null;
$$;

revoke all on function private.due_event_reminders(timestamptz, timestamptz) from public;
grant execute on function private.due_event_reminders(timestamptz, timestamptz) to service_role;

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.calendar_events enable row level security;
alter table public.calendar_event_attendees enable row level security;

revoke all on table public.calendar_events from anon, authenticated;
revoke all on table public.calendar_event_attendees from anon, authenticated;

grant select, insert, delete on table public.calendar_events to authenticated;
grant update (title, notes, location, category, starts_at, ends_at, all_day,
              recurrence, recurrence_until, reminder_minutes)
  on table public.calendar_events to authenticated;
grant select, insert, delete on table public.calendar_event_attendees to authenticated;

create policy "calendar_events: integrantes del hogar"
  on public.calendar_events for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));

create policy "calendar_event_attendees: integrantes del hogar"
  on public.calendar_event_attendees for all to authenticated
  using (private.is_household_member(household_id))
  with check (private.is_household_member(household_id));
