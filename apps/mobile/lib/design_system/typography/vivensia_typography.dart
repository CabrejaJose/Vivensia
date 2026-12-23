import 'package:material_ui/material_ui.dart';

/// Familias tipográficas empaquetadas (ver ADR 0003).
abstract final class VivFonts {
  static const heading = 'Manrope';
  static const body = 'Inter';
}

/// Escala tipográfica: Manrope para display/headline/title con tracking firme,
/// Inter para cuerpo y etiquetas. Respeta el escalado de texto del sistema.
abstract final class VivensiaTypography {
  static TextTheme textTheme(Color color) {
    TextStyle h(
      double size,
      double height,
      FontWeight weight, [
      double ls = 0,
    ]) => TextStyle(
      fontFamily: VivFonts.heading,
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: ls,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    TextStyle b(
      double size,
      double height,
      FontWeight weight, [
      double ls = 0,
    ]) => TextStyle(
      fontFamily: VivFonts.body,
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: ls,
      color: color,
    );

    return TextTheme(
      displayLarge: h(48, 54, FontWeight.w800, -1.2),
      displayMedium: h(40, 46, FontWeight.w800, -0.9),
      displaySmall: h(34, 40, FontWeight.w800, -0.7),
      headlineLarge: h(30, 36, FontWeight.w800, -0.6),
      headlineMedium: h(26, 32, FontWeight.w700, -0.4),
      headlineSmall: h(22, 28, FontWeight.w700, -0.3),
      titleLarge: h(20, 26, FontWeight.w700, -0.25),
      titleMedium: h(17, 23, FontWeight.w700, -0.15),
      titleSmall: h(15, 21, FontWeight.w600, -0.1),
      bodyLarge: b(16, 24, FontWeight.w400),
      bodyMedium: b(14, 20, FontWeight.w400),
      bodySmall: b(12, 16, FontWeight.w400, 0.1),
      labelLarge: b(15, 20, FontWeight.w600, 0.05),
      labelMedium: b(13, 18, FontWeight.w500, 0.15),
      labelSmall: b(11, 16, FontWeight.w600, 0.8),
    );
  }
}
