import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/contracts/shopping_list_sink.dart';
import '../../features/shopping/application/shopping_providers.dart';
import '../../features/shopping/domain/repositories/shopping_repository.dart';

/// Une el contrato [ShoppingListSink] con la función Compras.
final shoppingListSinkProvider = Provider<ShoppingListSink>(
  _ShoppingBridge.new,
);

class _ShoppingBridge implements ShoppingListSink {
  _ShoppingBridge(this._ref);

  final Ref _ref;

  @override
  Future<String> addAll(List<ShoppingRequest> items) async {
    try {
      final lists = await _ref.read(shoppingListsProvider.future);
      if (lists.isEmpty) throw ShoppingSinkFailure.noList;
      final selected = _ref.read(selectedListIdProvider);
      final list = lists.firstWhere(
        (l) => l.id == selected,
        orElse: () => lists.first,
      );
      // Los pendientes actuales evitan duplicar productos (el proveedor en
      // tiempo real puede no estar escuchándose fuera de la pestaña Compras).
      final repo = _ref.read(shoppingRepositoryProvider);
      final actions = _ref.read(shoppingActionsProvider);
      for (final item in items) {
        final current = await repo.watchItems(list.id).first;
        await actions.addByName(
          list.id,
          item.name,
          quantity: item.quantity,
          unit: item.unit,
          current: current,
        );
      }
      return list.name;
    } on ShoppingSinkFailure {
      rethrow;
    } on ShoppingFailure {
      throw ShoppingSinkFailure.failed;
    }
  }
}
