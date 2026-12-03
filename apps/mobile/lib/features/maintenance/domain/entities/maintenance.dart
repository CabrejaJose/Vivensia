enum AssetCategory { appliance, vehicle, electronics, home, other }

/// Equipo o bien del hogar (lavadora, coche, caldera…).
class HomeAsset {
  const HomeAsset({
    required this.id,
    required this.householdId,
    required this.name,
    this.category = AssetCategory.other,
    this.brand,
    this.model,
    this.purchasedOn,
    this.warrantyUntil,
    this.notes,
  });

  final String id;
  final String householdId;
  final String name;
  final AssetCategory category;
  final String? brand;
  final String? model;
  final DateTime? purchasedOn;
  final DateTime? warrantyUntil;
  final String? notes;
}

/// Revisión periódica (cada N meses) o única, opcionalmente ligada a un equipo.
class MaintenanceTask {
  const MaintenanceTask({
    required this.id,
    required this.householdId,
    required this.title,
    required this.firstDueOn,
    this.assetId,
    this.intervalMonths,
    this.lastDoneOn,
    this.notes,
  });

  final String id;
  final String householdId;
  final String title;
  final DateTime firstDueOn;
  final String? assetId;

  /// `null` = revisión única.
  final int? intervalMonths;

  /// La mantiene el servidor a partir del historial.
  final DateTime? lastDoneOn;
  final String? notes;

  bool get isRecurring => intervalMonths != null;
}

/// Registro de una revisión hecha. El coste va en céntimos en la moneda del
/// hogar (nunca `double` para dinero).
class MaintenanceLog {
  const MaintenanceLog({
    required this.id,
    required this.taskId,
    required this.doneOn,
    this.costCents,
    this.note,
    this.doneBy,
  });

  final String id;
  final String taskId;
  final DateTime doneOn;
  final int? costCents;
  final String? note;
  final String? doneBy;
}
