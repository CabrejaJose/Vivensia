-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0014 · Preferencias de notificaciones por usuario
--
-- Preparado para conectar el servicio de notificaciones push cuando existan
-- las credenciales en servidor (nunca claves de push en la app móvil).
-- Cada usuario solo lee y edita sus propias preferencias (RLS estricto).
-- ─────────────────────────────────────────────────────────────────────────

create table public.notification_preferences (
  user_id                uuid primary key references public.profiles (id) on delete cascade,
  cleaning_reminders     boolean not null default true,
  calendar_reminders     boolean not null default true,
  pantry_expiry_alerts   boolean not null default true,
  maintenance_reminders  boolean not null default true,
  document_expiry_alerts boolean not null default true,
  quiet_hours_start      smallint check (quiet_hours_start is null or quiet_hours_start between 0 and 23),
  quiet_hours_end        smallint check (quiet_hours_end is null or quiet_hours_end between 0 and 23),
  updated_at             timestamptz not null default now(),
  check (
    (quiet_hours_start is null and quiet_hours_end is null)
    or (quiet_hours_start is not null and quiet_hours_end is not null)
  )
);

create trigger notification_preferences_set_updated_at
  before update on public.notification_preferences
  for each row execute function private.set_updated_at();

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.notification_preferences enable row level security;

revoke all on table public.notification_preferences from anon, authenticated;

grant select, insert on table public.notification_preferences to authenticated;
grant update (
  cleaning_reminders,
  calendar_reminders,
  pantry_expiry_alerts,
  maintenance_reminders,
  document_expiry_alerts,
  quiet_hours_start,
  quiet_hours_end
) on table public.notification_preferences to authenticated;

create policy "notification_preferences: solo el propio usuario"
  on public.notification_preferences for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
