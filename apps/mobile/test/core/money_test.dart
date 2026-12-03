import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/core/utils/money.dart';

void main() {
  test('parseCents entiende formatos comunes y rechaza basura', () {
    expect(Money.parseCents('85'), 8500);
    expect(Money.parseCents('85,5'), 8550);
    expect(Money.parseCents('85.50'), 8550);
    expect(Money.parseCents('1.250,50'), 125050);
    expect(Money.parseCents('1,250.50'), 125050);
    expect(Money.parseCents('1.250'), 125000, reason: 'separador de miles');
    expect(Money.parseCents('RD\$ 99'), 9900);
    expect(Money.parseCents(''), isNull);
    expect(Money.parseCents('-5'), isNull);
  });

  test('centsFrom convierte numeric de la BD sin errores de coma flotante', () {
    expect(Money.centsFrom(0.1 + 0.2), 30);
    expect(Money.centsFrom('19.99'), 1999);
    expect(Money.centsFrom(85.5), 8550);
    expect(Money.centsFrom(null), isNull);
  });

  test('toDecimalString y operaciones', () {
    expect(const Money(125005, 'DOP').toDecimalString(), '1250.05');
    expect(const Money(-5, 'DOP').toDecimalString(), '-0.05');
    expect((const Money(100, 'USD') + const Money(250, 'USD')).cents, 350);
    expect(const Money(1999, 'USD').times(1.5).cents, 2999);
  });

  test('format usa la moneda del hogar', () {
    expect(const Money(125050, 'USD').format('en'), contains('1,250.50'));
    expect(const Money(125050, 'EUR').format('es'), contains('1.250,50'));
    expect(const Money(161100, 'DOP').format('es'), contains(r'RD$'));
    expect(const Money(161100, 'MXN').format('es'), contains(r'MX$'));
  });
}
