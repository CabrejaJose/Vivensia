import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/features/shopping/data/repositories/in_memory_shopping_repository.dart';
import 'package:vivensia/features/shopping/domain/entities/shopping.dart';
import 'package:vivensia/features/shopping/domain/shopping_rules.dart';

ShoppingItem _item(
  String name, {
  int? price,
  double? qty,
  bool checked = false,
}) => ShoppingItem(
  id: name,
  householdId: 'h',
  listId: 'l',
  name: name,
  priceCents: price,
  quantity: qty,
  isChecked: checked,
  category: guessAisle(name),
  createdAt: DateTime(2026),
);

void main() {
  test('sugiere pasillo en español e inglés, priorizando frases', () {
    expect(guessAisle('Leche descremada'), 'dairy');
    expect(guessAisle('Apples'), 'produce');
    expect(guessAisle('Jabón de lavaplatos'), 'cleaning');
    expect(guessAisle('Jabón de baño'), 'personal');
    expect(guessAisle('Pilas AA'), 'other');
  });

  test('estimación solo de pendientes y por cantidad', () {
    final items = [
      _item('Pollo', price: 18000, qty: 1.5),
      _item('Pan', price: 12000, checked: true),
      _item('Sal'),
    ];
    expect(estimatedCents(items), 27000);
  });

  test('agrupa por pasillo en orden de recorrido y evita duplicados', () {
    final groups = groupByAisle([
      _item('Detergente'),
      _item('Manzanas'),
      _item('Leche'),
    ]);
    expect(groups.keys.toList(), ['produce', 'dairy', 'cleaning']);
    expect(findPendingDuplicate([_item('Leche')], '  leche '), isNotNull);
    expect(
      findPendingDuplicate([_item('Leche', checked: true)], 'leche'),
      isNull,
    );
  });

  test('marcar como comprado alimenta frecuentes y último precio', () async {
    final repo = InMemoryShoppingRepository();
    final list = await repo.createList('h', 'Súper');
    final item = ShoppingItem(
      id: 'x',
      householdId: 'h',
      listId: list.id,
      name: 'Café',
      priceCents: 45000,
      createdAt: DateTime(2026),
    );
    await repo.addItem(item);
    await repo.addItem(item);
    expect(
      (await repo.watchItems(list.id).first),
      hasLength(1),
      reason: 'idempotente',
    );
    await repo.setChecked('x', checked: true);
    final [p] = await repo.fetchFrequentProducts('h');
    expect(p.name, 'Café');
    expect(p.timesBought, 1);
    expect(p.lastPriceCents, 45000);
  });
}
