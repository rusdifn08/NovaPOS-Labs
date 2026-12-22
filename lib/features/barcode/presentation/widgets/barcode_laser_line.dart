import 'package:flutter/material.dart';

/// Garis laser merah/cyan optik dengan efek pendar neon (glow) yang berosilasi naik-turun.
class BarcodeLaserLine extends StatelessWidget {
  const BarcodeLaserLine({
    required this.animationValue,
    this.color = const Color(0xFFEF4444), // Neon Red
    this.boxRect,
    super.key,
  });

  final double animationValue; // 0.0 to 1.0
  final Color color;
  final Rect? boxRect;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BarcodeLaserPainter(
        progress: animationValue,
        color: color,
        targetRect: boxRect,
      ),
      size: Size.infinite,
    );
  }
}

class _BarcodeLaserPainter extends CustomPainter {
  _BarcodeLaserPainter({
    required this.progress,
    required this.color,
    this.targetRect,
  });

  final double progress;
  final Color color;
  final Rect? targetRect;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = targetRect ?? Rect.fromLTWH(0, 0, size.width, size.height);
    final y = rect.top + (rect.height * progress);

    // 1. Soft glowing aura gradient
    final auraPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withAlpha(0),
          color.withAlpha(50),
          color.withAlpha(0),
        ],
      ).createShader(Rect.fromLTWH(rect.left, y - 18, rect.width, 36));

    canvas.drawRect(Rect.fromLTWH(rect.left, y - 18, rect.width, 36), auraPaint);

    // 2. Focused Sharp Laser Line
    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color.withAlpha(20),
          color,
          Colors.white,
          color,
          color.withAlpha(20),
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(Rect.fromLTWH(rect.left, y - 1.5, rect.width, 3))
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(rect.left + 8, y),
      Offset(rect.right - 8, y),
      linePaint,
    );

    // 3. Center Target Dot
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(rect.center.dx, y), 3.0, dotPaint);
  }

  @override
  bool shouldRepaint(_BarcodeLaserPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.targetRect != targetRect;
}
