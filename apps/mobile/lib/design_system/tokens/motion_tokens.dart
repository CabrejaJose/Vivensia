import 'package:flutter/animation.dart';

/// Duraciones y curvas de animación inspiradas en física táctil moderna.
abstract final class VivMotion {
  static const Duration press = Duration(milliseconds: 110);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration staggerStep = Duration(milliseconds: 45);

  /// Ciclo del brillo de los skeleton loaders.
  static const Duration shimmer = Duration(milliseconds: 1400);

  /// Curva principal fluida con desaceleración orgánica.
  static const Curve standard = Cubic(0.22, 1, 0.36, 1);
  static const Curve emphasized = Cubic(0.32, 0.72, 0, 1);
  static const Curve spring = Curves.easeOutBack;
}
