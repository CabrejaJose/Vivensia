/// Contrato para que otras funciones añadan productos a la lista de compras
/// sin depender de la función Compras (la implementa la capa `app`).
class ShoppingRequest {
  const ShoppingRequest(this.name, {this.quantity, this.unit});

  final String name;
  final double? quantity;
  final String? unit;
}

enum ShoppingSinkFailure implements Exception { noList, failed }

abstract interface class ShoppingListSink {
  /// Añade los productos a la lista activa (sin duplicar pendientes) y
  /// devuelve el nombre de la lista. Lanza [ShoppingSinkFailure].
  Future<String> addAll(List<ShoppingRequest> items);
}
