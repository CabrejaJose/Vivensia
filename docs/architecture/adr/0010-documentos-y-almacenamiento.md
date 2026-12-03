# ADR 0010 · Documentos del hogar y almacenamiento preparado

- **Estado**: Aceptada (2026-12-03)
- **Contexto**: La Fase 12 introduce documentos compartidos y privados del hogar (contratos, pólizas, garantías, identidad, salud) con control de caducidad. El almacenamiento de archivos binarios requiere un bucket privado de Supabase Storage configurado en entorno real, mientras que la app debe funcionar completa en modo demostración y sin secretos embebidos.

## Decisión
1. **Metadatos en PostgreSQL (`public.documents`)** con RLS estricto por `household_id` y `visibility` (`shared` | `private`), siguiendo el modelo de amenazas de `docs/security/documents-threat-model.md`.
2. **Almacenamiento binario desacoplado y preparado para conectar**: la tabla guarda los metadatos del adjunto (`storage_path`, `mime_type`, `size_bytes`) validados por lista blanca MIME y límite de 20 MB, pero no se hardcodean URLs públicas ni claves de almacenamiento en el cliente. Cuando el proyecto tenga un bucket privado `documents` en Supabase Storage, la carga/descarga usará URLs firmadas de corta duración respetando la misma convención de ruta `<household_id>/<document_id>/<nombre>`.
3. **Sin promesas de E2EE**: la UI y la documentación explican con precisión que los documentos privados son visibles solo para su autor dentro del hogar (RLS), sin afirmar cifrado de extremo a extremo.

## Consecuencias
- Los usuarios pueden registrar, buscar, filtrar por visibilidad/categoría y vigilar caducidades de documentos desde hoy tanto en modo demostración como con Supabase.
- La conexión posterior al bucket privado de Storage no requiere cambiar el esquema SQL ni las pantallas.
