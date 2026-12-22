import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Logo SVG / Vector Supernova POS dengan efek supernova starburst,
/// orbit ring kosmik, dan tipografi modern profesional.
class SupernovaLogo extends StatelessWidget {
  const SupernovaLogo({
    this.size = 38,
    this.showText = true,
    this.showTagline = true,
    this.isCompact = false,
    super.key,
  });

  final double size;
  final bool showText;
  final bool showTagline;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Hero(
      tag: 'supernova_logo_mark',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.3),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F4C81),
              Color(0xFF1E3A8A),
              Color(0xFF312E81),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2563EB).withAlpha(90),
              blurRadius: size * 0.45,
              offset: Offset(0, size * 0.15),
            ),
          ],
          border: Border.all(
            color: Colors.white.withAlpha(50),
            width: 1.2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.3),
          child: CustomPaint(
            painter: _SupernovaVectorPainter(),
            size: Size(size, size),
          ),
        ),
      ),
    );

    if (!showText) return iconWidget;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        iconWidget,
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFF0F172A),
                          Color(0xFF1E3A8A),
                          Color(0xFF2563EB),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        'SUPERNOVA',
                        style: TextStyle(
                          fontFamily: 'Jakarta',
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                        ),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withAlpha(80),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Text(
                        'POS',
                        style: TextStyle(
                          fontFamily: 'Jakarta',
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (showTagline) ...[
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        'ENTERPRISE OFFLINE • RUST LAN',
                        style: TextStyle(
                          fontFamily: 'Jakarta',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
    ],
  );
  }
}

/// Custom Vector Painter rendering supernova starburst & cosmic ring
class _SupernovaVectorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    // Background cosmic subtle glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF38BDF8).withAlpha(160),
          const Color(0xFF6366F1).withAlpha(60),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.2));
    canvas.drawCircle(center, radius * 1.1, glowPaint);

    // Cosmic orbit ring
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04
      ..shader = const SweepGradient(
        colors: [
          Color(0xFF38BDF8),
          Color(0xFF818CF8),
          Color(0xFFC084FC),
          Color(0xFF38BDF8),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.75));

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 5);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 1.5,
        height: radius * 0.8,
      ),
      ringPaint,
    );
    canvas.restore();

    // 4 Primary 4-point Supernova Rays (Diamond Star)
    final starPath = Path();
    final outerR = radius * 0.85;
    final innerR = radius * 0.22;

    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - (math.pi / 2);
      final r = (i % 2 == 0) ? outerR : innerR;
      final x = center.dx + math.cos(angle) * r;
      final y = center.dy + math.sin(angle) * r;
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();

    final starPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white,
          Color(0xFFE0F2FE),
          Color(0xFF93C5FD),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerR));

    canvas.drawPath(starPath, starPaint);

    // Core bright star spark
    final corePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.18, corePaint);

    // Micro orbital dot
    final dotPaint = Paint()..color = const Color(0xFFFDE047);
    final dotAngle = math.pi / 3;
    final dotX = center.dx + math.cos(dotAngle) * (radius * 0.72);
    final dotY = center.dy + math.sin(dotAngle) * (radius * 0.38);
    canvas.drawCircle(Offset(dotX, dotY), size.width * 0.055, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
