-- ─────────────────────────────────────────────────────────────────────────
-- Vivensia · 0012 · Documentos del hogar (compartidos y privados)
--
-- Modelo de amenazas en `docs/security/documents-threat-model.md` y ADR 0010.
-- Los documentos `private` solo los ve, edita y borra su autor (`owner_id`),
-- ni siquiera un `owner`/`admin` del hogar. `owner_id` lo sella el servidor
-- y no es modificable. Metadatos de archivo preparados para bucket privado
-- de Supabase Storage (lista blanca MIME, máx. 20 MB, ruta prefijada).
-- ─────────────────────────────────────────────────────────────────────────

create table public.documents (
  id           uuid primary key,
  household_id uuid not null references public.households (id) on delete cascade,
  owner_id     uuid not null references public.profiles (id) on delete cascade,
  visibility   text not null default 'shared'
    check (visibility in ('shared', 'private')),
  title        text not null check (char_length(btrim(title)) between 1 and 120),
  category     text not null default 'other'
    check (category in ('identity', 'home', 'vehicle', 'health', 'finance', 'warranty', 'other')),
  expires_on   date,
  notes        text check (notes is null or char_length(notes) <= 500),
  -- Preparado para conectar un bucket privado de Supabase Storage.
  storage_path text check (
    storage_path is null
    or (
      char_length(storage_path) <= 255
      and position('..' in storage_path) = 0
      and storage_path like household_id::text || '/' || id::text || '/%'
    )
  ),
  mime_type    text check (
    mime_type is null
    or mime_type in (
      'application/pdf',
      'image/jpeg',
      'image/png',
      'image/webp',
      'text/plain'
    )
  ),
  size_bytes   integer check (size_bytes is null or size_bytes between 1 and 20971520),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  check (
    (storage_path is null and mime_type is null and size_bytes is null)
    or (storage_path is not null and mime_type is not null and size_bytes is not null)
  )
);

create index documents_household_idx on public.documents (household_id, visibility);
create index documents_owner_idx on public.documents (owner_id);

create trigger documents_set_updated_at before update on public.documents
  for each row execute function private.set_updated_at();

-- La autoría del documento la fija el servidor (inmutable).
create or replace function private.stamp_document_owner()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.owner_id := (select auth.uid());
  return new;
end;
$$;

revoke all on function private.stamp_document_owner() from public;

create trigger documents_stamp_owner
  before insert on public.documents
  for each row execute function private.stamp_document_owner();

-- ── Privilegios y RLS ────────────────────────────────────────────────────

alter table public.documents enable row level security;

revoke all on table public.documents from anon, authenticated;

grant select, insert, delete on table public.documents to authenticated;
-- `owner_id` y `household_id` nunca son editables.
grant update (title, category, visibility, expires_on, notes, storage_path, mime_type, size_bytes)
  on table public.documents to authenticated;

create policy "documents: ver compartidos del hogar o privados propios"
  on public.documents for select to authenticated
  using (
    private.is_household_member(household_id)
    and (visibility = 'shared' or owner_id = (select auth.uid()))
  );

create policy "documents: crear en mi hogar"
  on public.documents for insert to authenticated
  with check (private.is_household_member(household_id));

-- Solo el autor puede editar sus privados o pasar un documento a privado.
create policy "documents: editar compartidos o privados propios"
  on public.documents for update to authenticated
  using (
    private.is_household_member(household_id)
    and (owner_id = (select auth.uid()) or visibility = 'shared')
  )
  with check (
    private.is_household_member(household_id)
    and (owner_id = (select auth.uid()) or visibility = 'shared')
  );

-- Privados: solo su autor. Compartidos: autor u owner/admin del hogar.
create policy "documents: borrar propios o compartidos si gestiono el hogar"
  on public.documents for delete to authenticated
  using (
    private.is_household_member(household_id)
    and (
      owner_id = (select auth.uid())
      or (
        visibility = 'shared'
        and private.household_role_of(household_id) in ('owner', 'admin')
      )
    )
  );
