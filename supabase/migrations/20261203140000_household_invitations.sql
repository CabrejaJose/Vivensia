-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0005 · Invitaciones a hogares
--
-- Un owner/admin genera un código de un solo uso (8 caracteres sin
-- ambigüedades, caduca en 7 días). Quien lo canjea entra con el rol indicado
-- (nunca owner). Altas solo mediante funciones: no hay INSERT directo.
-- ─────────────────────────────────────────────────────────────────────────

create table public.household_invitations (
  id           uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  code         text not null unique check (code ~ '^[A-HJ-NP-Z2-9]{8}$'),
  role         public.household_role not null default 'member'
                 check (role in ('admin', 'member')),
  created_by   uuid references public.profiles (id) on delete set null,
  created_at   timestamptz not null default now(),
  expires_at   timestamptz not null default now() + interval '7 days',
  accepted_by  uuid references public.profiles (id) on delete set null,
  accepted_at  timestamptz,
  check (expires_at > created_at)
);

comment on table public.household_invitations is
  'Códigos de invitación de un solo uso. Se borran al revocarlos.';

create index household_invitations_household_idx
  on public.household_invitations (household_id);

alter table public.household_invitations enable row level security;

-- Código aleatorio: 32 símbolos sin 0/O/1/I, a partir de bytes de UUID v4
-- (sin depender de pgcrypto).
create or replace function private.random_invitation_code()
returns text
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_bytes bytea := uuid_send(gen_random_uuid());
  v_code text := '';
begin
  for i in 0..7 loop
    v_code := v_code || substr(v_alphabet, (get_byte(v_bytes, i) % 32) + 1, 1);
  end loop;
  return v_code;
end;
$$;

revoke all on function private.random_invitation_code() from public;

create or replace function public.create_household_invitation(
  p_household_id uuid,
  p_role public.household_role default 'member'
)
returns public.household_invitations
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid  uuid := (select auth.uid());
  v_role public.household_role;
  v_inv  public.household_invitations;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;

  v_role := private.household_role_of(p_household_id);
  if v_role is null or v_role not in ('owner', 'admin') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_role = 'owner' or (v_role = 'admin' and p_role = 'admin') then
    -- Nadie invita como owner; un admin solo invita members.
    raise exception 'forbidden' using errcode = '42501';
  end if;

  -- Límite anti-abuso de invitaciones vigentes por hogar.
  if (
    select count(*) from public.household_invitations i
    where i.household_id = p_household_id
      and i.accepted_at is null
      and i.expires_at > now()
  ) >= 20 then
    raise exception 'invitation_limit_reached' using errcode = 'P0001';
  end if;

  loop
    begin
      insert into public.household_invitations (household_id, code, role, created_by)
      values (p_household_id, private.random_invitation_code(), p_role, v_uid)
      returning * into v_inv;
      exit;
    exception when unique_violation then
      -- Colisión de código (muy improbable): reintentar.
    end;
  end loop;

  return v_inv;
end;
$$;

create or replace function public.accept_household_invitation(p_code text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_inv public.household_invitations;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;

  select * into v_inv
  from public.household_invitations i
  where i.code = upper(btrim(p_code))
  for update;

  -- Mismo error para código inexistente o ya usado: no revela información.
  if v_inv.id is null or v_inv.accepted_at is not null then
    raise exception 'invalid_invitation' using errcode = 'P0001';
  end if;
  if v_inv.expires_at <= now() then
    raise exception 'invitation_expired' using errcode = 'P0001';
  end if;
  if exists (
    select 1 from public.household_members m
    where m.household_id = v_inv.household_id and m.user_id = v_uid
  ) then
    raise exception 'already_member' using errcode = 'P0001';
  end if;

  insert into public.household_members (household_id, user_id, role)
  values (v_inv.household_id, v_uid, v_inv.role);

  update public.household_invitations
     set accepted_by = v_uid, accepted_at = now()
   where id = v_inv.id;

  return v_inv.household_id;
end;
$$;

-- ── Privilegios y políticas ──────────────────────────────────────────────

revoke all on table public.household_invitations from anon, authenticated;
grant select, delete on table public.household_invitations to authenticated;

revoke all on function public.create_household_invitation(uuid, public.household_role) from public, anon;
revoke all on function public.accept_household_invitation(text) from public, anon;
grant execute on function public.create_household_invitation(uuid, public.household_role) to authenticated;
grant execute on function public.accept_household_invitation(text) to authenticated;

create policy "household_invitations: ver si soy owner o admin"
  on public.household_invitations for select to authenticated
  using (private.household_role_of(household_id) in ('owner', 'admin'));

create policy "household_invitations: revocar si soy owner o admin"
  on public.household_invitations for delete to authenticated
  using (private.household_role_of(household_id) in ('owner', 'admin'));
