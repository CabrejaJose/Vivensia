import 'package:intl/intl.dart';

/// Importe exacto en unidades menores (céntimos) con su moneda ISO 4217.
/// Nunca usar `double` para dinero (ver AGENTS.md).
class Money implements Comparable<Money> {
  const Money(this.cents, this.currency);

  const Money.zero(this.currency) : cents = 0;

  final int cents;
  final String currency;

  /// Convierte un `numeric` de PostgreSQL (llega como número o texto) sin
  /// errores de coma flotante: se trabaja sobre su representación decimal.
  static int? centsFrom(Object? value) {
    if (value == null) return null;
    final text = value is num ? value.toStringAsFixed(2) : value.toString();
    return parseCents(text);
  }

  /// Interpreta texto escrito por el usuario ("1.250,5", "1250.50", "85")
  /// y devuelve céntimos, o null si no es un importe válido.
  static int? parseCents(String input) {
    final s = input.trim().replaceAll(RegExp(r'[^\d.,-]'), '');
    if (s.isEmpty || s.startsWith('-')) return null;
    final lastSep = s.lastIndexOf(RegExp(r'[.,]'));
    String whole;
    String frac;
    if (lastSep >= 0 && s.length - lastSep - 1 <= 2) {
      whole = s.substring(0, lastSep).replaceAll(RegExp(r'[.,]'), '');
      frac = s.substring(lastSep + 1).padRight(2, '0');
    } else {
      whole = s.replaceAll(RegExp(r'[.,]'), '');
      frac = '00';
    }
    if (whole.isEmpty) whole = '0';
    final w = int.tryParse(whole);
    final f = int.tryParse(frac);
    if (w == null || f == null) return null;
    return w * 100 + f;
  }

  /// Representación decimal exacta para enviar a la BD ("1250.50").
  String toDecimalString() {
    final abs = cents.abs();
    final sign = cents < 0 ? '-' : '';
    return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
  }

  Money operator +(Money other) {
    assert(other.currency == currency, 'Monedas distintas');
    return Money(cents + other.cents, currency);
  }

  Money operator -(Money other) {
    assert(other.currency == currency, 'Monedas distintas');
    return Money(cents - other.cents, currency);
  }

  /// Multiplica por una cantidad (p. ej. 1,5 kg) redondeando al céntimo.
  Money times(num factor) => Money((cents * factor).round(), currency);

  /// Símbolos inequívocos para monedas que comparten "\$" con el dólar.
  static const _symbols = {
    'DOP': r'RD$',
    'MXN': r'MX$',
    'COP': r'COL$',
    'ARS': r'AR$',
    'CLP': r'CLP$',
    'UYU': r'$U',
    'CAD': r'CA$',
    'BRL': r'R$',
    'NIO': r'C$',
  };

  String format(String locale) {
    final symbol = _symbols[currency];
    final f = symbol == null
        ? NumberFormat.simpleCurrency(locale: locale, name: currency)
        : NumberFormat.currency(locale: locale, name: currency, symbol: symbol);
    return f.format(cents / 100);
  }

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  @override
  bool operator ==(Object other) =>
      other is Money && other.cents == cents && other.currency == currency;

  @override
  int get hashCode => Object.hash(cents, currency);

  @override
  String toString() => '${toDecimalString()} $currency';
}
