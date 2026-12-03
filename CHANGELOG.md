# Changelog

Todos los cambios relevantes de Vivensia se documentan aquí.
Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/)
y versionado [SemVer](https://semver.org/lang/es/).

## [Unreleased]

### Added
- Fase 14 · Automatizaciones: conexiones configurables entre módulos (Limpieza → Puntos,
  Mantenimiento → Puntos, Mantenimiento → Agenda y Despensa baja → Compras) mediante
  contratos en `core` y puente en `app/integrations/` (ADR 0009), con deshacer automático e
  historial. Migración + RLS + pruebas SQL.
- Fase 04 · Inicio: panel principal conectado con los datos reales del hogar activo (limpieza,
  compras, eventos de hoy en la zona horaria del hogar, despensa, mantenimiento, documentos e
  integrantes) mediante puente en `app/integrations/` (ADR 0009); eliminada la insignia
  "Próximamente" del acceso al Asistente.
- Configuración, Notificaciones y Fase 15 · Asistente: preferencias de notificaciones por
  usuario con horario de silencio (migración + RLS + pruebas SQL, preparado para push),
  pantalla de Configuración y Asistente local sin dependencia de IA con `AssistantGateway`
  preparado para conectar proveedor en servidor. Todos los módulos dejan de mostrar "Próximamente".
- Fase 13 · Gamificación / Mi familia: planta colaborativa del hogar con meta semanal, reparto
  de carga doméstica entre integrantes, racha, logros y registro de puntos con deshacer desde
  *Mi familia*. Migración + RLS + pruebas SQL.
- Fase 12 · Documentos: documentos compartidos y privados del hogar con modelo de amenazas y
  ADR 0010, control de caducidades, búsqueda/filtros y metadatos de adjuntos preparados para
  bucket privado (lista blanca MIME, máx. 20 MB). Migración + RLS estricto + pruebas SQL.
- Fase 11 · Mantenimiento: equipos del hogar con control de garantías, revisiones periódicas o
  únicas con estados (vencida/próxima/completada), registro con coste exacto (`Money`) e
  historial con deshacer. Migración + RLS + 24 pruebas SQL.
- Fases 09–10 · Recetas, menús y Despensa: recetario con ingredientes interpretados y
  raciones ajustables, menú semanal, despensa con caducidad y existencias bajas; añadir lo que
  falta a la compra mediante contrato de `core` (ADR 0009). Migración + RLS + 20 pruebas SQL.
- Fase 08 · Calendario: pestaña Agenda con vista de mes/semana, eventos con asistentes,
  recurrencia simple y recordatorios preparados para push; horas en la zona horaria del hogar
  (ADR 0008). Migración + RLS + 19 pruebas SQL. Componente `VivFilterChips`.
- Fase 07 · Finanzas: cuentas compartidas y personales (privadas por RLS), movimientos,
  categorías predeterminadas, presupuestos mensuales, gastos recurrentes, división de gastos y
  saldos entre integrantes con pagos sugeridos. Migración + RLS + 22 pruebas SQL.
- Fase 06 · Compras: listas colaborativas en tiempo real, pasillos sugeridos, frecuentes,
  coste estimado en la moneda del hogar, catálogo con último precio y tarjetas de fidelidad.
  Migración + RLS + 20 pruebas SQL. Tipo `Money` para importes exactos.
- Fase 05 · Limpieza: habitaciones, tareas recurrentes con indicador de necesidad, responsable y
  rotación circular, completar con deshacer (idempotente) e historial. Migración + RLS + 22
  pruebas SQL. Pestaña Tareas real.

### Fixed
- Prueba de integración Android: Finanzas ya no es "Próximamente".
- `VivProgressBar` ya no desborda con texto grande; botón flotante con estilo del sistema.
- Fase 03 · Hogares: invitaciones con código de un solo uso (migración + RLS + 21 pruebas SQL),
  crear hogar, unirse con código, hogar activo persistente, selector de hogares y pantalla
  Mi familia (roles, invitaciones, salir y eliminar). Componente `VivAvatar`.
- Decisión: modo continuo para generar las funciones "Próximamente" en orden.

### Fixed
- CI: la prueba en emulador tiene límite de tiempo y un reintento ante relanzamientos de la
  actividad del emulador (antes podía quedar colgada hasta el límite del job).

### Added
- Fase 02 · Hito 2.3: perfil del usuario (`profiles`), onboarding con nombre e idioma,
  pantalla Mi perfil, idioma del perfil aplicado a la app y saludo personalizado.
- Fase 02 · Hito 2.1: autenticación con Supabase (PKCE) y sesión en almacenamiento seguro;
  bienvenida, registro, inicio de sesión, recuperación de contraseña y cierre de sesión;
  guardia de rutas; modo demostración sin backend; componentes `VivNotice` y `VivBrandMark`.
- ADR 0007 (autenticación, sesión y modo demostración).

### Changed
- Configuración: `SUPABASE_ANON_KEY` → `SUPABASE_PUBLISHABLE_KEY` (el SDK marca `anonKey` como obsoleto).
- Sprint 01 · Hito 7: prueba de integración en dispositivo (`integration_test`) y job de CI
  con emulador Android API 34 que publica capturas y el APK debug como artefactos.
- Reporte final del Sprint 01 (`docs/sprints/sprint-01-report.md`).

### Fixed
- CI: repositorios explícitos para plugins de Gradle (el build interno de Flutter solo
  consultaba el Gradle Plugin Portal).
- Sprint 01 · Hito 6: `supabase/config.toml` local, migraciones de `profiles`, `households`
  y `household_members` con RLS, `create_household()` atómico, protección del último owner
  y sucesión al eliminar cuentas.
- `scripts/test-db.sh` y 66 aserciones de base de datos (aislamiento entre hogares); job de CI.
- `AppConfig` con `SUPABASE_URL`/`SUPABASE_ANON_KEY` y ejemplos de configuración por entorno.
- ADR 0005 (acceso por hogar) y 0006 (pruebas de BD sin Docker); estrategia de autenticación.
- Sprint 01 · Hito 5: navegación principal con barra inferior (Inicio, Tareas, Compras,
  Agenda, Más), dashboard conceptual con datos de ejemplo identificados, pantallas
  "Próximamente" para funciones futuras y pestaña Más con selector de tema.
- Feature dashboard con capas dominio/datos/aplicación/presentación y estados de carga/error.
- `clockProvider` para controlar la hora en pruebas.
- Pruebas de navegación, dashboard y desbordamientos (4 tamaños × 2 temas).

### Changed
- El acceso al sistema de diseño pasa de Inicio a Más → Desarrollo.
- Sprint 01 · Hito 4: sistema de diseño (tokens, temas claro/oscuro/sistema, tipografía
  Manrope + Inter empaquetada, iconos Lucide, 13 componentes `Viv*`).
- Pantalla de demostración de componentes (solo builds de desarrollo), textos es/en.
- Pruebas de contraste WCAG AA (62 pares), tema, componentes y desbordamientos en 3 tamaños.
- Capturas reales renderizadas en `apps/mobile/screenshots/goldens/`.
- ADR 0004 (iconografía Lucide).
- Sprint 01 · Hito 3: app Flutter en `apps/mobile` (`com.vivensia.app`, nombre "Vivensia").
- Riverpod, GoRouter, localización es/en, `AppConfig` por entorno y manejo global de errores.
- Lints estrictos (`strict-casts`, `strict-inference`, `strict-raw-types`).
- Pruebas unitarias y de widgets iniciales (9).
- CI fijado a Flutter 3.50.1.
- Sprint 01 · Hito 2: estructura inicial del repositorio.
- Documentación de producto, arquitectura (ADR 0001–0003), base de datos,
  diseño, seguridad, pruebas, despliegue y sprint 01.
- `AGENTS.md` con las reglas permanentes para agentes de IA.
- `.gitignore`, `.gitattributes`, `.editorconfig` y `.env.example` sin secretos.
- Script `scripts/check-secrets.sh` y workflow de CI (higiene + Flutter condicional).
