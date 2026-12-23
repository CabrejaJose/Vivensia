import 'package:flutter/painting.dart';

/// Paleta primitiva de Vivensia — Modern Bento Azul Índigo & Perla.
///
/// **No usar directamente en pantallas.** Las pantallas consumen colores
/// semánticos a través de `Theme.of(context).colorScheme` y
/// `context.vivColors` (ver `theme/vivensia_colors.dart`).
abstract final class VivensiaPalette {
  // ── Marca (Modern Bento Azul Índigo & Perla) ───────────────────
  static const green600 = Color(0xFF3B5BDB); // Índigo eléctrico principal
  static const sage400 = Color(0xFF22B8CF); // Cian brillante (decorativo/barras)
  static const cream50 = Color(0xFFF4F6FA); // Perla grisáceo ultra limpio
  static const terracotta400 = Color(0xFFF97316); // Coral/naranja cálido (decorativo)
  static const green900 = Color(0xFF111827); // Tinta pizarra profunda
  static const gold400 = Color(0xFFF59E0B); // Ámbar dorado cálido
  static const white = Color(0xFFFFFFFF);
  static const sage100 = Color(0xFFE0E7FF); // Índigo suave claro
  static const green950 = Color(0xFF0B1020); // Medianoche azul profundo (oscuro)

  // ── Hero Indigo & Derivados WCAG AA ────────────────────────────
  static const heroIndigoDeep = Color(0xFF1E2A78); // Inicio gradiente hero
  static const heroIndigoBright = Color(0xFF3B5BDB); // Fin gradiente hero
  static const heroIndigoDarkStart = Color(0xFF1A245E); // Hero oscuro inicio
  static const heroIndigoDarkEnd = Color(0xFF2D43A6); // Hero oscuro fin

  static const green700 = Color(0xFF2B44B8); // texto/enlace índigo sobre perla
  static const green300 = Color(0xFF819CFF); // primario luminoso en tema oscuro
  static const green800 = Color(0xFF1D2C59); // contenedor primario oscuro
  static const green850 = Color(0xFF162144); // gradiente tonal oscuro
  static const green100 = Color(0xFFE0E7FF); // texto sobre contenedor oscuro
  static const sage50 = Color(0xFFEEF2FF);
  static const sage200 = Color(0xFFD6E0FF);
  static const terracotta600 = Color(0xFFC2410C); // terciario coral WCAG AA
  static const terracotta300 = Color(0xFFFDBA74); // terciario en tema oscuro
  static const terracotta100 = Color(0xFFFFEDD5);
  static const terracotta200 = Color(0xFFFED7AA);
  static const terracotta900 = Color(0xFF431407);
  static const terracotta800 = Color(0xFF4A2512);
  static const terracotta850 = Color(0xFF361A0D);

  // ── Neutros perla y medianoche ─────────────────────────────────
  static const neutral50 = Color(0xFFF9FAFC);
  static const neutral100 = Color(0xFFEEF1F6);
  static const neutral150 = Color(0xFFE5E9F2);
  static const neutral200 = Color(0xFFDCE2EE);
  static const neutral300 = Color(0xFFCBD5E1);
  static const neutral500 = Color(0xFF6B7280);
  static const neutral600 = Color(0xFF4B5563);
  static const neutralDark100 = Color(0xFFF1F5F9);
  static const neutralDark300 = Color(0xFF94A3B8);
  static const neutralDark500 = Color(0xFF64748B);
  static const neutralDark700 = Color(0xFF263455);
  static const neutralDark800 = Color(0xFF223052);
  static const neutralDark850 = Color(0xFF19233D);
  static const neutralDark900 = Color(0xFF121A2E);

  // ── Estados ────────────────────────────────────────────────────
  static const red700 = Color(0xFFDC2626);
  static const red100 = Color(0xFFFEE2E2);
  static const red900 = Color(0xFF450A0A);
  static const red200 = Color(0xFFFCA5A5);
  static const red800 = Color(0xFF7F1D1D);
  static const red850 = Color(0xFF4C1414);
  static const success700 = Color(0xFF0F766E);
  static const success100 = Color(0xFFCCFBF1);
  static const success300 = Color(0xFF5EEAD4);
  static const success850 = Color(0xFF113834);
  static const warning700 = Color(0xFF9A5B00);
  static const warning100 = Color(0xFFFEF3C7);
  static const warning300 = Color(0xFFFCD34D);
  static const warning850 = Color(0xFF3E2D0F);
  static const info700 = Color(0xFF0369A1);
  static const info100 = Color(0xFFE0F2FE);
  static const info300 = Color(0xFF7DD3FC);
  static const info850 = Color(0xFF122E47);
  static const gold800 = Color(0xFF6B4708);
  static const gold850 = Color(0xFF3B290D);
}
