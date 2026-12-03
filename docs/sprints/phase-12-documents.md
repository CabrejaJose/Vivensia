# Fase 12 · Documentos

Estado: **EN REVISIÓN** (modo continuo, 2026-12-03)

## Alcance entregado

### Seguridad y arquitectura
- Modelo de amenazas: `docs/security/documents-threat-model.md`.
- ADR 0010 (`docs/architecture/adr/0010-documentos-y-almacenamiento.md`): metadatos en PostgreSQL + almacenamiento binario preparado para conectar bucket privado con URLs firmadas, sin afirmar E2EE.

### Base de datos (`20261203210000_documents.sql`)
- `documents`: visibilidad `shared` o `private`, categoría (`identity`, `home`, `vehicle`, `health`, `finance`, `warranty`, `other`), fecha de caducidad, notas y metadatos de adjunto (`storage_path`, `mime_type`, `size_bytes`) validados por prefijo `<household_id>/<id>/`, sin `..`, lista blanca MIME y límite de 20 MB.
- `owner_id` sellado por trigger (`auth.uid()`) e inmutable.
- RLS estricto: los documentos `private` solo los ve, edita y borra su autor (ni siquiera `owner`/`admin` del hogar); un miembro no puede pasar a `private` un documento compartido de otro.
- `supabase/tests/database/12_documents_test.sql`: aislamiento por hogar, privacidad estricta frente a `owner`, bloqueo de secuestro de visibilidad, validación de ruta/MIME/tamaño.

### App
- Dominio: clasificación de caducidad (`expired`, `expiringSoon` ≤ 30 días, `valid`, `none`), búsqueda y filtro por visibilidad, formateo de tamaño y validación de adjuntos.
- Datos: repositorio Supabase + repositorio en memoria con datos de demostración (compartidos y privados).
- Pantallas: Documentos (búsqueda, filtro Todos/Del hogar/Privados, avisos de caducidad), detalle con estado del adjunto (preparado para bucket privado) y formulario con aviso de privacidad.
- `AppModule.documents` deja de ser "Próximamente".

## Pruebas
- SQL: las 12 suites de `supabase/tests/database/` en verde sobre PostgreSQL 18.3.
- Flutter: **329 pruebas en verde** (`flutter test`: reglas de documentos, flujos de lista/filtros/creación privada/detalle/borrado, desbordamiento en 4 tamaños × 2 temas hasta texto 2×). `flutter analyze` sin incidencias.

## Pendiente / fuera de alcance
- Subida y descarga real de archivos binarios mediante URLs firmadas (se conectará cuando exista el bucket privado `documents` en Supabase Storage).
- Recordatorios push de caducidad (fase de notificaciones).
