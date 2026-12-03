import 'entities/shopping.dart';

/// Pasillos en orden de recorrido habitual de un supermercado.
const aisleKeys = [
  'produce',
  'bakery',
  'dairy',
  'meat',
  'pantry',
  'frozen',
  'drinks',
  'cleaning',
  'personal',
  'baby',
  'pets',
  'other',
];

const _keywords = <String, List<String>>{
  'produce': [
    'manzana',
    'plátano',
    'platano',
    'guineo',
    'tomate',
    'cebolla',
    'ajo',
    'papa',
    'patata',
    'lechuga',
    'zanahoria',
    'aguacate',
    'limón',
    'limon',
    'naranja',
    'fruta',
    'verdura',
    'apple',
    'banana',
    'tomato',
    'onion',
    'garlic',
    'potato',
    'lettuce',
    'carrot',
    'avocado',
    'lemon',
    'orange',
  ],
  'bakery': ['pan', 'galleta', 'bizcocho', 'bread', 'bagel', 'cookie', 'cake'],
  'dairy': [
    'leche',
    'queso',
    'yogur',
    'mantequilla',
    'huevo',
    'crema',
    'milk',
    'cheese',
    'yogurt',
    'butter',
    'egg',
    'cream',
  ],
  'meat': [
    'pollo',
    'carne',
    'res',
    'cerdo',
    'pescado',
    'jamón',
    'jamon',
    'salami',
    'chicken',
    'beef',
    'pork',
    'fish',
    'ham',
    'meat',
  ],
  'pantry': [
    'arroz',
    'habichuela',
    'frijol',
    'pasta',
    'aceite',
    'sal',
    'azúcar',
    'azucar',
    'harina',
    'café',
    'cafe',
    'atún',
    'atun',
    'salsa',
    'rice',
    'beans',
    'oil',
    'salt',
    'sugar',
    'flour',
    'coffee',
    'tuna',
    'sauce',
    'cereal',
  ],
  'frozen': ['helado', 'congelad', 'ice cream', 'frozen'],
  'drinks': [
    'agua',
    'jugo',
    'refresco',
    'cerveza',
    'vino',
    'soda',
    'water',
    'juice',
    'beer',
    'wine',
  ],
  'cleaning': [
    'detergente',
    'cloro',
    'jabón de platos',
    'jabón de ropa',
    'jabón de fregar',
    'suavizante',
    'lavaplatos',
    'esponja',
    'papel toalla',
    'bolsas',
    'detergent',
    'bleach',
    'sponge',
    'dish soap',
    'trash bag',
  ],
  'personal': [
    'champú',
    'champu',
    'pasta dental',
    'cepillo',
    'desodorante',
    'papel higiénico',
    'papel higienico',
    'jabón',
    'jabon',
    'shampoo',
    'toothpaste',
    'toothbrush',
    'deodorant',
    'toilet paper',
    'soap',
  ],
  'baby': [
    'pañal',
    'panal',
    'toallitas',
    'fórmula',
    'formula',
    'diaper',
    'wipes',
  ],
  'pets': ['perro', 'gato', 'mascota', 'arena', 'dog', 'cat', 'pet', 'litter'],
};

/// Sugiere un pasillo a partir del nombre (es/en). 'other' si no hay pista.
String guessAisle(String name) {
  final n = name.toLowerCase();
  // Las frases específicas (p. ej. "jabón de platos") ganan a las palabras sueltas.
  String? best;
  var bestLength = 0;
  _keywords.forEach((aisle, words) {
    for (final w in words) {
      if (n.contains(w) && w.length > bestLength) {
        best = aisle;
        bestLength = w.length;
      }
    }
  });
  return best ?? 'other';
}

/// Coste estimado (céntimos) de los productos pendientes con precio conocido.
int estimatedCents(Iterable<ShoppingItem> items) => items
    .where((i) => !i.isChecked)
    .fold(0, (sum, i) => sum + (i.lineCents ?? 0));

/// Pendientes agrupados por pasillo, en orden de recorrido.
Map<String, List<ShoppingItem>> groupByAisle(Iterable<ShoppingItem> items) {
  final groups = <String, List<ShoppingItem>>{};
  for (final key in aisleKeys) {
    final inAisle =
        items.where((i) => !i.isChecked && i.category == key).toList()..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    if (inAisle.isNotEmpty) groups[key] = inAisle;
  }
  final unknown = items.where(
    (i) => !i.isChecked && !aisleKeys.contains(i.category),
  );
  if (unknown.isNotEmpty) groups.putIfAbsent('other', () => []).addAll(unknown);
  return groups;
}

/// Evita duplicados al añadir: devuelve el pendiente con el mismo nombre.
ShoppingItem? findPendingDuplicate(Iterable<ShoppingItem> items, String name) {
  final n = name.trim().toLowerCase();
  return items
      .where((i) => !i.isChecked && i.name.trim().toLowerCase() == n)
      .firstOrNull;
}

enum ShoppingNameError { empty, tooLong }

ShoppingNameError? validateShoppingName(String value, {int max = 80}) {
  final v = value.trim();
  if (v.isEmpty) return ShoppingNameError.empty;
  if (v.length > max) return ShoppingNameError.tooLong;
  return null;
}
