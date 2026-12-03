# Fase 03 — Hogares

**Estado:** EN REVISIÓN (modo continuo, 2026-12-03)

## Alcance entregado
- **Backend** (`20261203140000_household_invitations.sql`): `household_invitations` con códigos de
  un solo uso (8 símbolos sin 0/O/1/I, caducan en 7 días), `create_household_invitation()`
  (owner invita admin/member; admin solo member; nunca owner; máx. 20 vigentes) y
  `accept_household_invitation()` (mismo error para inexistente o usado; `already_member`;
  `invitation_expired`). RLS: solo owner/admin ven y revocan invitaciones de su hogar.
- **App** (`features/households`): `Household`, `HouseholdMember`, `HouseholdInvitation`, roles;
  `SupabaseHouseholdRepository` y `InMemoryHouseholdRepository` (modo demo y pruebas, con las
  mismas reglas que el servidor).
- **Hogar activo** persistido localmente (`KeyValueStore` sobre `SharedPreferencesAsync`).
- **Guardia**: con sesión y perfil completo pero sin hogar → "Tu hogar" (crear o unirse).
- **Pantallas**: Tu hogar, Nuevo hogar (moneda y zona horaria sugeridas por el dispositivo con
  `flutter_timezone` e `intl`), Unirme con código, selector de hogares desde Inicio y
  **Mi familia** (datos del hogar, integrantes con roles, cambiar rol, quitar, invitar con código
  copiable, invitaciones pendientes y revocar, salir y eliminar hogar).
- Componente nuevo `VivAvatar`.

## Validación
- BD: 87 aserciones (21 nuevas de invitaciones).
- Flutter: 224/224 pruebas; desbordamientos en 4 tamaños para las pantallas nuevas.
- Capturas: 27 (4 nuevas).

## Pendiente
- Validación contra Supabase real (staging).
- Compartir el código con la hoja nativa del sistema (`share_plus`) en lugar de solo copiar.
