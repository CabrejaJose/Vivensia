import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/integrations/home_summary_bridge.dart';
import '../domain/entities/home_summary.dart';
import '../domain/repositories/home_summary_repository.dart';

/// Por defecto agrega datos reales del hogar activo (en modo demo o Supabase).
/// En pruebas unitarias puede sobrescribirse con un repositorio falso.
final homeSummaryRepositoryProvider = Provider<HomeSummaryRepository>(
  buildLiveHomeSummaryRepository,
);

/// Resumen del hogar activo. Sin reintentos automáticos: el usuario
/// reintenta desde el estado de error.
final homeSummaryProvider = FutureProvider<HomeSummary>(
  (ref) => ref.watch(homeSummaryRepositoryProvider).fetchSummary(),
  retry: (retryCount, error) => null,
);
