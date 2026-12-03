import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/assistant/presentation/screens/assistant_screen.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/domain/auth_status.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/automations/presentation/screens/automations_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/cleaning/presentation/screens/cleaning_history_screen.dart';
import '../../features/cleaning/presentation/screens/cleaning_screen.dart';
import '../../features/cleaning/presentation/screens/room_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/documents/presentation/screens/document_detail_screen.dart';
import '../../features/documents/presentation/screens/documents_screen.dart';
import '../../features/finances/presentation/screens/finance_detail_screens.dart';
import '../../features/finances/presentation/screens/finances_screen.dart';
import '../../features/gamification/presentation/screens/gamification_screen.dart';
import '../../features/households/application/household_providers.dart';
import '../../features/households/domain/entities/household.dart';
import '../../features/households/presentation/screens/create_household_screen.dart';
import '../../features/households/presentation/screens/family_screen.dart';
import '../../features/households/presentation/screens/household_setup_screen.dart';
import '../../features/households/presentation/screens/join_household_screen.dart';
import '../../features/kitchen/presentation/screens/meal_plan_screen.dart';
import '../../features/kitchen/presentation/screens/pantry_screen.dart';
import '../../features/kitchen/presentation/screens/recipe_detail_screen.dart';
import '../../features/kitchen/presentation/screens/recipes_screen.dart';
import '../../features/maintenance/presentation/screens/maintenance_detail_screen.dart';
import '../../features/maintenance/presentation/screens/maintenance_screen.dart';
import '../../features/profile/application/profile_providers.dart';
import '../../features/profile/domain/entities/user_profile.dart';
import '../../features/profile/presentation/screens/onboarding_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/notifications_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/shopping/presentation/screens/loyalty_cards_screen.dart';
import '../../features/shopping/presentation/screens/shopping_screen.dart';
import '../dev/design_system_showcase_screen.dart';
import '../navigation/app_module.dart';
import '../navigation/app_shell.dart';
import '../navigation/coming_soon_screen.dart';
import '../navigation/more_screen.dart';
import 'app_routes.dart';
import 'auth_redirect.dart';
import 'route_error_screen.dart';

/// Router principal con barra inferior persistente (StatefulShellRoute) y
/// guardia de autenticación.
final appRouterProvider = Provider<GoRouter>((ref) {
  GoRoute tab(String path, Widget screen) =>
      GoRoute(path: path, builder: (context, state) => screen);

  // Estado síncrono (sesión + perfil) para la guardia; notifica al router.
  final guard = ValueNotifier<(AuthStatus?, ProfileGate, HouseholdGate)>((
    null,
    ProfileGate.loading,
    HouseholdGate.loading,
  ));
  ref.listen<AsyncValue<AuthStatus>>(authStatusProvider, (_, next) {
    final status = switch (next) {
      AsyncData(:final value) => value,
      AsyncError() => const AuthSignedOut(),
      _ => guard.value.$1,
    };
    guard.value = (status, guard.value.$2, guard.value.$3);
  }, fireImmediately: true);
  ref.listen<AsyncValue<UserProfile?>>(myProfileProvider, (_, next) {
    final gate = next.isLoading && !next.hasValue
        ? ProfileGate.loading
        // Ante un error no se bloquea el acceso (la app sigue usable).
        : next.hasError
        ? ProfileGate.ready
        : next.value?.isComplete == false
        ? ProfileGate.incomplete
        : ProfileGate.ready;
    guard.value = (guard.value.$1, gate, guard.value.$3);
  }, fireImmediately: true);
  ref.listen<AsyncValue<List<Household>>>(myHouseholdsProvider, (_, next) {
    final gate = next.isLoading && !next.hasValue
        ? HouseholdGate.loading
        // Ante un error no se bloquea el acceso (las pantallas lo muestran).
        : next.hasError
        ? HouseholdGate.ready
        : (next.value?.isEmpty ?? true)
        ? HouseholdGate.none
        : HouseholdGate.ready;
    guard.value = (guard.value.$1, guard.value.$2, gate);
  }, fireImmediately: true);
  ref.onDispose(guard.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: guard,
    redirect: (context, state) => authRedirect(
      guard.value.$1,
      state.matchedLocation,
      profile: guard.value.$2,
      household: guard.value.$3,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.householdSetup,
        builder: (context, state) => const HouseholdSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.householdCreate,
        builder: (context, state) => const CreateHouseholdScreen(),
      ),
      GoRoute(
        path: AppRoutes.householdJoin,
        builder: (context, state) => const JoinHouseholdScreen(),
      ),
      GoRoute(
        path: AppRoutes.family,
        builder: (context, state) => const FamilyScreen(),
        routes: [
          GoRoute(
            path: 'progress',
            builder: (context, state) => const GamificationScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.recipes,
        builder: (context, state) => const RecipesScreen(),
        routes: [
          GoRoute(
            path: 'plan',
            builder: (context, state) => const MealPlanScreen(),
          ),
          GoRoute(
            path: 'r/:recipeId',
            builder: (context, state) =>
                RecipeDetailScreen(recipeId: state.pathParameters['recipeId']!),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.pantry,
        builder: (context, state) => const PantryScreen(),
      ),
      GoRoute(
        path: AppRoutes.maintenance,
        builder: (context, state) => const MaintenanceScreen(),
        routes: [
          GoRoute(
            path: 't/:taskId',
            builder: (context, state) => MaintenanceDetailScreen(
              taskId: state.pathParameters['taskId']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.documents,
        builder: (context, state) => const DocumentsScreen(),
        routes: [
          GoRoute(
            path: 'd/:documentId',
            builder: (context, state) => DocumentDetailScreen(
              documentId: state.pathParameters['documentId']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.automations,
        builder: (context, state) => const AutomationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.assistant,
        builder: (context, state) => const AssistantScreen(),
      ),
      GoRoute(
        path: AppRoutes.finances,
        builder: (context, state) => const FinancesScreen(),
        routes: [
          GoRoute(
            path: 'transactions',
            builder: (context, state) => const TransactionsScreen(),
          ),
          GoRoute(
            path: 'accounts',
            builder: (context, state) => const AccountsScreen(),
          ),
          GoRoute(
            path: 'budgets',
            builder: (context, state) => const BudgetsScreen(),
          ),
          GoRoute(
            path: 'recurring',
            builder: (context, state) => const RecurringScreen(),
          ),
          GoRoute(
            path: 'balances',
            builder: (context, state) => const BalancesScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [tab(AppRoutes.home, const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tasks,
                builder: (context, state) => const CleaningScreen(),
                routes: [
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => const CleaningHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'room/:roomId',
                    builder: (context, state) =>
                        RoomScreen(roomId: state.pathParameters['roomId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.shopping,
                builder: (context, state) => const ShoppingScreen(),
                routes: [
                  GoRoute(
                    path: 'cards',
                    builder: (context, state) => const LoyaltyCardsScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [tab(AppRoutes.agenda, const CalendarScreen())],
          ),
          StatefulShellBranch(
            routes: [tab(AppRoutes.more, const MoreScreen())],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.modulePattern,
        // Enlaces antiguos a funciones que ya tienen pantalla propia.
        redirect: (context, state) {
          final module = AppModule.fromId(state.pathParameters['id']);
          return module?.tabRoute ?? module?.screenRoute;
        },
        builder: (context, state) {
          final module = AppModule.fromId(state.pathParameters['id']);
          return module == null
              ? const RouteErrorScreen()
              : ComingSoonScreen(module: module);
        },
      ),
      if (!kReleaseMode)
        GoRoute(
          path: AppRoutes.designSystem,
          builder: (context, state) => const DesignSystemShowcaseScreen(),
        ),
    ],
    errorBuilder: (context, state) => const RouteErrorScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
});
