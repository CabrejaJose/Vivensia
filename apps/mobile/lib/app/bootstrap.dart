import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/error_reporter.dart';
import '../core/network/supabase_initializer.dart';
import '../core/storage/key_value_store.dart';
import '../core/utils/device_defaults.dart';
import '../features/auth/application/auth_providers.dart';
import '../features/auth/data/repositories/preview_auth_repository.dart';
import '../features/auth/data/repositories/supabase_auth_repository.dart';
import '../features/automations/application/automations_providers.dart';
import '../features/automations/data/repositories/supabase_automations_repository.dart';
import '../features/calendar/application/calendar_providers.dart';
import '../features/calendar/data/repositories/supabase_calendar_repository.dart';
import '../features/cleaning/application/cleaning_providers.dart';
import '../features/cleaning/data/repositories/supabase_cleaning_repository.dart';
import '../features/documents/application/documents_providers.dart';
import '../features/documents/data/repositories/supabase_documents_repository.dart';
import '../features/finances/application/finance_providers.dart';
import '../features/finances/data/repositories/supabase_finance_repository.dart';
import '../features/gamification/application/gamification_providers.dart';
import '../features/gamification/data/repositories/supabase_gamification_repository.dart';
import '../features/households/application/household_providers.dart';
import '../features/households/data/repositories/supabase_household_repository.dart';
import '../features/kitchen/application/kitchen_providers.dart';
import '../features/kitchen/data/repositories/supabase_kitchen_repository.dart';
import '../features/maintenance/application/maintenance_providers.dart';
import '../features/maintenance/data/repositories/supabase_maintenance_repository.dart';
import '../features/profile/application/profile_providers.dart';
import '../features/profile/data/repositories/supabase_profile_repository.dart';
import '../features/settings/application/settings_providers.dart';
import '../features/settings/data/repositories/supabase_settings_repository.dart';
import '../features/shopping/application/shopping_providers.dart';
import '../features/shopping/data/repositories/supabase_shopping_repository.dart';
import 'app.dart';
import 'config/app_config.dart';

/// Inicializa la app: configuración, manejo global de errores y Riverpod.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  const reporter = ErrorReporter();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    reporter.report(
      details.exception,
      details.stack ?? StackTrace.current,
      context: 'flutter',
    );
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    reporter.report(error, stackTrace, context: 'platform');
    return true;
  };

  final supabase = await initializeSupabase(config);
  final deviceDefaults = await resolveDeviceDefaults();

  if (kReleaseMode) {
    // Evita la pantalla gris/roja de error en producción.
    ErrorWidget.builder = (_) => const SizedBox.shrink();
  }

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        errorReporterProvider.overrideWithValue(reporter),
        keyValueStoreProvider.overrideWithValue(SharedPreferencesStore()),
        deviceDefaultsProvider.overrideWithValue(deviceDefaults),
        if (supabase == null && config.authPreview)
          authRepositoryProvider.overrideWithValue(PreviewAuthRepository()),
        if (supabase != null) ...[
          authRepositoryProvider.overrideWithValue(
            SupabaseAuthRepository(supabase.auth),
          ),
          profileRepositoryProvider.overrideWithValue(
            SupabaseProfileRepository(supabase),
          ),
          householdRepositoryProvider.overrideWithValue(
            SupabaseHouseholdRepository(supabase),
          ),
          cleaningRepositoryProvider.overrideWithValue(
            SupabaseCleaningRepository(supabase),
          ),
          shoppingRepositoryProvider.overrideWithValue(
            SupabaseShoppingRepository(supabase),
          ),
          financeRepositoryProvider.overrideWithValue(
            SupabaseFinanceRepository(supabase),
          ),
          calendarRepositoryProvider.overrideWithValue(
            SupabaseCalendarRepository(supabase),
          ),
          kitchenRepositoryProvider.overrideWithValue(
            SupabaseKitchenRepository(supabase),
          ),
          maintenanceRepositoryProvider.overrideWithValue(
            SupabaseMaintenanceRepository(supabase),
          ),
          documentsRepositoryProvider.overrideWithValue(
            SupabaseDocumentsRepository(supabase),
          ),
          gamificationRepositoryProvider.overrideWithValue(
            SupabaseGamificationRepository(supabase),
          ),
          settingsRepositoryProvider.overrideWithValue(
            SupabaseSettingsRepository(supabase),
          ),
          automationsRepositoryProvider.overrideWithValue(
            SupabaseAutomationsRepository(supabase),
          ),
        ],
      ],
      child: const VivensiaApp(),
    ),
  );
}
