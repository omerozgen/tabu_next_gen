import 'package:flutter/material.dart';

/// Uygulamanın oyun temalı renk paleti
class GamePalette {
  GamePalette._();

  static const Color primary = Color(0xFF7C3AED); // mor
  static const Color secondary = Color(0xFF06B6D4); // camgöbeği
  static const Color accent = Color(0xFFFF4D67); // canlı pembe-kırmızı
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);

  static const List<Color> backgroundGradient = <Color>[
    Color(0xFF0F1020),
    Color(0xFF13142B),
    Color(0xFF1A1C3A),
  ];

  static const List<Color> glowGradientPrimary = <Color>[
    primary,
    Color(0xFF9333EA),
    Color(0xFFA855F7),
  ];

  static const List<Color> glowGradientAccent = <Color>[
    accent,
    Color(0xFFFF6B8A),
  ];
}
