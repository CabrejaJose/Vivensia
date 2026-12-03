import '../../features/auth/domain/auth_status.dart';
import 'app_routes.dart';

/// Estado del perfil para la guardia (solo relevante con sesión).
enum ProfileGate { loading, incomplete, ready }

/// Estado de los hogares para la guardia (solo relevante con sesión).
enum HouseholdGate { loading, none, ready }

/// Decide la redirección según la sesión y el perfil.
///
/// - Cargando sesión → pantalla de carga.
/// - Demo (sin backend) → la app sin rutas de auth ni onboarding.
/// - Sin sesión → solo rutas de auth.
/// - Con sesión: perfil cargando → carga; sin nombre → onboarding;
///   sin hogar → crear o unirse; todo listo → la app.
String? authRedirect(
  AuthStatus? status,
  String location, {
  ProfileGate profile = ProfileGate.ready,
  HouseholdGate household = HouseholdGate.ready,
}) {
  final isAuthRoute = AppRoutes.authRoutes.contains(location);
  final isSplash = location == AppRoutes.splash;
  final isOnboarding = location == AppRoutes.onboarding;
  final isSetup = location == AppRoutes.householdSetup;
  final isHouseholdEntry =
      location == AppRoutes.householdCreate ||
      location == AppRoutes.householdJoin;
  final leavesApp = isAuthRoute || isSplash || isOnboarding || isSetup;

  switch (status) {
    case null:
      return isSplash ? null : AppRoutes.splash;
    case AuthDemo():
      // En demo no hay cuenta: tampoco pantalla de perfil.
      return leavesApp || location == AppRoutes.profile ? AppRoutes.home : null;
    case AuthSignedOut():
      return isAuthRoute ? null : AppRoutes.welcome;
    case AuthSignedIn():
      return switch (profile) {
        ProfileGate.loading => isSplash ? null : AppRoutes.splash,
        ProfileGate.incomplete => isOnboarding ? null : AppRoutes.onboarding,
        ProfileGate.ready => switch (household) {
          HouseholdGate.loading => isSplash ? null : AppRoutes.splash,
          // Sin hogar: solo crear uno o unirse con un código.
          HouseholdGate.none =>
            isSetup || isHouseholdEntry ? null : AppRoutes.householdSetup,
          HouseholdGate.ready => leavesApp ? AppRoutes.home : null,
        },
      };
  }
}
