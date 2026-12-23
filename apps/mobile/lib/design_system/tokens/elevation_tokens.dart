import 'package:flutter/painting.dart';

/// Sombras difusas tintadas en índigo profundo para profundidad limpia estilo Bento.
abstract final class VivElevation {
  static const List<BoxShadow> none = [];

  static const List<BoxShadow> low = [
    BoxShadow(color: Color(0x0A1E2A78), blurRadius: 14, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x051E2A78), blurRadius: 3, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> medium = [
    BoxShadow(color: Color(0x141E2A78), blurRadius: 24, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x081E2A78), blurRadius: 6, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> high = [
    BoxShadow(color: Color(0x241E2A78), blurRadius: 34, offset: Offset(0, 14)),
    BoxShadow(color: Color(0x0D1E2A78), blurRadius: 10, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> darkLow = [
    BoxShadow(color: Color(0x38000000), blurRadius: 16, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> darkMedium = [
    BoxShadow(color: Color(0x52000000), blurRadius: 28, offset: Offset(0, 10)),
  ];
}
