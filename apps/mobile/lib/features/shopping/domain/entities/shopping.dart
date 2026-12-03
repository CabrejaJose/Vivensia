/// Lista de compras del hogar.
class ShoppingList {
  const ShoppingList({
    required this.id,
    required this.householdId,
    required this.name,
  });

  final String id;
  final String householdId;
  final String name;
}

/// Producto de una lista. El precio estimado va en céntimos (exacto).
class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.householdId,
    required this.listId,
    required this.name,
    required this.createdAt,
    this.quantity,
    this.unit,
    this.category = 'other',
    this.note,
    this.priceCents,
    this.isChecked = false,
    this.checkedBy,
  });

  final String id;
  final String householdId;
  final String listId;
  final String name;
  final double? quantity;
  final String? unit;

  /// Pasillo (ver `aisleKeys`).
  final String category;
  final String? note;

  /// Precio estimado por unidad, en céntimos.
  final int? priceCents;
  final bool isChecked;
  final String? checkedBy;
  final DateTime createdAt;

  /// Coste estimado de la línea (precio × cantidad), en céntimos.
  int? get lineCents =>
      priceCents == null ? null : (priceCents! * (quantity ?? 1)).round();

  ShoppingItem copyWith({
    String? name,
    double? quantity,
    bool clearQuantity = false,
    String? unit,
    bool clearUnit = false,
    String? category,
    String? note,
    int? priceCents,
    bool clearPrice = false,
    bool? isChecked,
  }) => ShoppingItem(
    id: id,
    householdId: householdId,
    listId: listId,
    name: name ?? this.name,
    quantity: clearQuantity ? null : (quantity ?? this.quantity),
    unit: clearUnit ? null : (unit ?? this.unit),
    category: category ?? this.category,
    note: note ?? this.note,
    priceCents: clearPrice ? null : (priceCents ?? this.priceCents),
    isChecked: isChecked ?? this.isChecked,
    checkedBy: checkedBy,
    createdAt: createdAt,
  );
}

/// Producto del catálogo del hogar (frecuentes y último precio).
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.timesBought,
    this.defaultUnit,
    this.lastPriceCents,
  });

  final String id;
  final String name;
  final String category;
  final String? defaultUnit;
  final int? lastPriceCents;
  final int timesBought;
}

/// Tarjeta de fidelidad de una tienda.
class LoyaltyCard {
  const LoyaltyCard({
    required this.id,
    required this.store,
    required this.cardNumber,
    this.holderName,
  });

  final String id;
  final String store;
  final String cardNumber;
  final String? holderName;
}
