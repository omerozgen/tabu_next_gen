import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game_palette.dart';

class CircularTimer extends StatelessWidget {
  final double progress; // 0..1
  final String label;
  final double size;

  const CircularTimer({
    super.key,
    required this.progress,
    required this.label,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _GlowArcPainter(clamped: clamped),
          ),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _GlowArcPainter extends CustomPainter {
  final double clamped;
  _GlowArcPainter({required this.clamped});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 6;

    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = Colors.white.withValues(alpha: 0.08);

    final gradient = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: 1.5 * math.pi,
      colors: const [
        GamePalette.secondary,
        GamePalette.accent,
        GamePalette.primary,
      ],
    );
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10
      ..shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      );

    // Arkaplan çemberi
    canvas.drawCircle(center, radius, bg);

    // İlerleme yayı
    final sweep = clamped * 2 * math.pi;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -math.pi / 2, sweep, false, fg);
  }

  @override
  bool shouldRepaint(covariant _GlowArcPainter oldDelegate) =>
      oldDelegate.clamped != clamped;
}
