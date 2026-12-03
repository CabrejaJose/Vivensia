# Configuración, Notificaciones y Fase 15 · Asistente (IA)

Estado: **EN REVISIÓN** (modo continuo, 2026-12-03)

## Alcance entregado

### Configuración y notificaciones
- **Base de datos (`20261203230000_notification_preferences.sql`)**: tabla `notification_preferences` por usuario con categorías (`cleaning_reminders`, `calendar_reminders`, `pantry_expiry_alerts`, `maintenance_reminders`, `document_expiry_alerts`) y horario de silencio (`quiet_hours_start`/`quiet_hours_end`, 0–23). RLS estricto (`user_id = auth.uid()`).
- **Pruebas SQL (`14_notifications_test.sql`)**: aislamiento por usuario, validación de rango horario y consistencia inicio/fin.
- **App**: `SettingsScreen` (`/settings`, tema, acceso a notificaciones, hogar activo, versión/modo) y `NotificationsScreen` (`/notifications`, interruptores por categoría, presets de silencio y aviso de que los envíos push se activarán al conectar el servicio en servidor, sin claves en el cliente).

### Fase 15 · Asistente (preparado para IA)
- **Contrato desacoplado (`AssistantGateway`)**: permite conectar un proveedor conversacional en servidor (Edge Function) sin incluir claves de IA en la app móvil.
- **Motor local determinista (`LocalAssistantGateway` + `classifyAssistantQuery`)**: la app funciona sin depender de la IA; clasifica consultas en español/inglés por módulo del hogar y ofrece accesos directos en un toque.
- **App**: `AssistantScreen` (`/assistant`) con chips de consulta rápida, chat local y botones de navegación directa a cada módulo.
- Con esto **todos los módulos de `AppModule` tienen pantalla real** (ninguno muestra ya "Próximamente").

## Pruebas
- SQL: las 14 suites de `supabase/tests/database/` en verde sobre PostgreSQL 18.3.
- Flutter: **337 pruebas en verde** (`flutter test`: reglas de horario de silencio, clasificación de consultas, flujos de Configuración/Notificaciones/Asistente, navegación desde Inicio y desbordamiento en 4 tamaños × 2 temas hasta texto 2×). `flutter analyze` sin incidencias.

## Pendiente / fuera de alcance
- Envío real de notificaciones push (FCM/APNs desde servidor cuando existan credenciales).
- Conexión del `AssistantGateway` a Edge Function de IA (cuando existan claves en servidor), voz y OCR.
