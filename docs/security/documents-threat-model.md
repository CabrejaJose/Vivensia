# Modelo de amenazas · Documentos del hogar (Fase 12)

Fecha: 2026-12-03

## 1. Activos protegidos
- **Metadatos de documentos** (`public.documents`): título, categoría, notas, fecha de caducidad, visibilidad (`shared` / `private`), referencia de archivo (`storage_path`, `mime_type`, `size_bytes`).
- **Archivos adjuntos** (cuando el bucket privado de Supabase Storage esté conectado): PDF e imágenes (contratos, pólizas, garantías, documentos de identidad o salud).

## 2. Fronteras de confianza y actores
- **Usuario anónimo (`anon`)**: sin acceso a metadatos ni a archivos.
- **Integrante de otro hogar**: sin acceso alguno; aislamiento estricto por `household_id`.
- **Integrante del mismo hogar (`member`, `admin`, `owner`)**:
  - Puede ver documentos `shared` de su hogar.
  - **Nunca** puede ver, editar ni borrar documentos `private` de otro integrante — ni siquiera si tiene rol `owner` o `admin`.
- **Autor del documento (`owner_id`)**:
  - Fijado por el servidor mediante trigger (`auth.uid()`), inmutable.
  - Único autorizado a leer/editar/borrar sus documentos `private` y el único que puede cambiar un documento suyo entre `shared` y `private`.

## 3. Amenazas y mitigaciones

| Amenaza | Mitigación |
|---|---|
| Acceso cruzado entre hogares | RLS obligatorio en `public.documents` con `private.is_household_member(household_id)`. |
| Lectura de documentos privados por otro miembro (incluyendo `owner`/`admin`) | Política `SELECT` exige `visibility = 'shared' or owner_id = (select auth.uid())`. |
| Secuestro de documento compartido (un miembro lo vuelve `private` o cambia `owner_id`) | `owner_id` sellado por trigger en `INSERT` y excluido de `GRANT UPDATE`; política `UPDATE` impide cambiar `visibility` a alguien que no sea `owner_id`. |
| Borrado no autorizado | `private`: solo `owner_id`. `shared`: solo `owner_id` o `owner`/`admin` del hogar. |
| URL pública filtrada o enumerable | Bucket **privado** (nunca público); descarga solo con URL firmada de corta duración generada tras validar RLS; rutas con prefijo `<household_id>/<document_id>/<archivo>` sin traversal (`..`). |
| Archivos maliciosos o abusivos | Lista blanca de tipos MIME (`application/pdf`, `image/jpeg`, `image/png`, `image/webp`, `text/plain`) y límite estricto de 20 MB (`20971520` bytes) validados en BD y cliente. |
| Fuga en logs o telemetría | Nunca registrar contenido, rutas firmadas ni notas sensibles en logs (`ErrorReporter` no incluye payloads). |

## 4. Transparencia criptográfica (regla de `AGENTS.md`)
- Los documentos se protegen con **TLS en tránsito** y **cifrado en reposo gestionado por el proveedor** (PostgreSQL / Supabase Storage) más control de acceso RLS.
- **No** se afirma cifrado de extremo a extremo (E2EE), porque no está implementado ni verificado; el servidor puede aplicar reglas de acceso y generar URLs firmadas. Si en el futuro se añade E2EE en cliente, requerirá un ADR y auditoría propios.
