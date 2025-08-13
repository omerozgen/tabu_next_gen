import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'game_palette.dart';

/// Dinamik, oyun hissiyatı veren gradient + partikül benzeri blur daireler
class GameBackground extends StatelessWidget {
  final Widget child;
  const GameBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Ana gradient arka plan
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: GamePalette.backgroundGradient,
            ),
          ),
        ),
        // Glowlu bulanık daireler
        const _BlurCircles(),
        // İçerik
        child,
      ],
    );
  }
}

class _BlurCircles extends StatelessWidget {
  const _BlurCircles();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          _circle(const Offset(-60, 120), 220, GamePalette.glowGradientPrimary),
          _circle(const Offset(280, -40), 180, GamePalette.glowGradientAccent),
          _circle(const Offset(-80, 520), 260, GamePalette.glowGradientPrimary),
          _circle(const Offset(260, 660), 200, GamePalette.glowGradientAccent),
        ],
      ),
    );
  }

  Widget _circle(Offset offset, double size, List<Color> colors) {
    return Positioned(
      left: offset.dx,
      top: offset.dy,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.3),
              blurRadius: size * 0.6,
              spreadRadius: size * 0.1,
            ),
          ],
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: const SizedBox.shrink(),
        ),
      ),
    );
  }
}
