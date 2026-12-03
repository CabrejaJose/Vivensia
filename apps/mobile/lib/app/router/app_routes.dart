/// Rutas de la app. Centralizadas para evitar strings dispersos.
abstract final class AppRoutes {
  // Pestañas de la barra inferior.
  static const home = '/';
  static const tasks = '/tasks';
  static const cleaningHistory = '/tasks/history';
  static String cleaningRoom(String id) => '/tasks/room/$id';
  static const shopping = '/shopping';
  static const loyaltyCards = '/shopping/cards';
  static const agenda = '/agenda';
  static const more = '/more';

  /// Pantalla de una función (por ahora, "Próximamente").
  static const modulePattern = '/module/:id';
  static String module(String id) => '/module/$id';

  // Autenticación.
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';

  static const onboarding = '/onboarding';

  // Hogares.
  static const householdSetup = '/households/setup';
  static const householdCreate = '/households/new';
  static const householdJoin = '/households/join';
  static const family = '/family';
  static const familyProgress = '/family/progress';
  static const profile = '/profile';

  // Cocina.
  static const recipes = '/recipes';
  static const mealPlan = '/recipes/plan';
  static String recipe(String id) => '/recipes/r/$id';
  static const pantry = '/pantry';

  // Mantenimiento.
  static const maintenance = '/maintenance';
  static String maintenanceTask(String id) => '/maintenance/t/$id';

  // Documentos.
  static const documents = '/documents';
  static String document(String id) => '/documents/d/$id';

  // Configuración, notificaciones, automatizaciones y asistente.
  static const settings = '/settings';
  static const notifications = '/notifications';
  static const automations = '/automations';
  static const assistant = '/assistant';

  // Finanzas.
  static const finances = '/finances';
  static const financeTransactions = '/finances/transactions';
  static const financeAccounts = '/finances/accounts';
  static const financeBudgets = '/finances/budgets';
  static const financeRecurring = '/finances/recurring';
  static const financeBalances = '/finances/balances';

  /// Rutas accesibles sin sesión.
  static const authRoutes = {welcome, signIn, signUp, forgotPassword};

  /// Solo en builds de desarrollo.
  static const designSystem = '/dev/design-system';
}
