/// Resumen del hogar mostrado en Inicio.
///
/// Solo contadores: no incluye importes ni datos privados de otros
/// integrantes.
class HomeSummary {
  const HomeSummary({
    required this.pendingTasks,
    required this.shoppingItems,
    required this.upcomingEvents,
    required this.pantryItems,
    required this.upcomingMaintenance,
    required this.familyMembers,
    required this.isDemo,
    this.recipesCount = 0,
    this.documentAlerts = 0,
  });

  final int pendingTasks;
  final int shoppingItems;
  final int upcomingEvents;
  final int pantryItems;
  final int upcomingMaintenance;
  final int familyMembers;
  final int recipesCount;
  final int documentAlerts;

  /// `true` si los datos son de demostración y deben identificarse como tales.
  final bool isDemo;
}
