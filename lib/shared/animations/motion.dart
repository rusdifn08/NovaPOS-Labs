import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Elemen masuk dengan fade + slide (+ scale opsional) setelah [delay].
/// Gunakan `delay: staggerDelay(index)` untuk efek berurutan pada list/grid.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 460),
    this.offset = const Offset(0, 18),
    this.scale = 1,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double scale;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

/// Delay bertahap yang dibatasi supaya list panjang tetap terasa cepat.
Duration staggerDelay(int index, {int stepMs = 45, int maxSteps = 10}) =>
    Duration(milliseconds: math.min(index, maxSteps) * stepMs);

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    _t = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _t,
        child: widget.child,
        builder: (_, child) {
          final v = _t.value;
          return Opacity(
            opacity: v.clamp(0, 1),
            child: Transform.translate(
              offset: Offset(
                  widget.offset.dx * (1 - v), widget.offset.dy * (1 - v)),
              child: Transform.scale(
                scale: widget.scale + (1 - widget.scale) * v,
                child: child,
              ),
            ),
          );
        },
      );
}

/// Umpan balik tekan: mengecil sedikit saat ditekan, naik saat di-hover.
class PressableScale extends StatefulWidget {
  const PressableScale({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = .96,
    this.hoverScale = 1.0,
    this.cursor,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final double hoverScale;
  final MouseCursor? cursor;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    final scale = !enabled
        ? 1.0
        : _pressed
            ? widget.pressedScale
            : (_hover ? widget.hoverScale : 1.0);
    return MouseRegion(
      cursor: widget.cursor ??
          (enabled ? SystemMouseCursors.click : MouseCursor.defer),
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: scale,
          duration: AppMotion.fast,
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Titik status "live" dengan cincin berdenyut.
class PulseDot extends StatefulWidget {
  const PulseDot({this.color = AppColors.success, this.size = 8, super.key});
  final Color color;
  final double size;

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.size * 2.6,
        height: widget.size * 2.6,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => Stack(alignment: Alignment.center, children: [
            Container(
              width: widget.size * (1 + 1.6 * _c.value),
              height: widget.size * (1 + 1.6 * _c.value),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color
                    .withAlpha((110 * (1 - _c.value)).round().clamp(0, 255)),
              ),
            ),
            Container(
              width: widget.size,
              height: widget.size,
              decoration:
                  BoxDecoration(shape: BoxShape.circle, color: widget.color),
            ),
          ]),
        ),
      );
}

/// Angka yang beranimasi (count-up) setiap nilainya berubah.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 900),
    super.key,
  });

  final num value;
  final String Function(num v) format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value.toDouble()),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Text(format(v), style: style, maxLines: 1),
      );
}

/// Efek kilau (shimmer) menyapu ke kanan — untuk loading & proses AI.
class ShimmerSweep extends StatefulWidget {
  const ShimmerSweep({
    required this.child,
    this.enabled = true,
    this.color = Colors.white,
    this.duration = const Duration(milliseconds: 1500),
    super.key,
  });

  final Widget child;
  final bool enabled;
  final Color color;
  final Duration duration;

  @override
  State<ShimmerSweep> createState() => _ShimmerSweepState();
}

class _ShimmerSweepState extends State<ShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    if (widget.enabled) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant ShimmerSweep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled != oldWidget.enabled) {
      if (widget.enabled) {
        _c.repeat();
      } else {
        _c.stop();
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (rect) {
          final dx = rect.width * (_c.value * 2 - .5);
          return LinearGradient(
            colors: [
              widget.color.withAlpha(0),
              widget.color.withAlpha(110),
              widget.color.withAlpha(0),
            ],
            stops: const [0, .5, 1],
          ).createShader(Rect.fromLTWH(dx - rect.width * .35, 0,
              rect.width * .7, rect.height));
        },
        child: child,
      ),
    );
  }
}

/// Gerakan mengambang halus (naik-turun) untuk ilustrasi & ikon hero.
class FloatingAnim extends StatefulWidget {
  const FloatingAnim(
      {required this.child, this.distance = 6, this.periodMs = 2600, super.key});
  final Widget child;
  final double distance;
  final int periodMs;

  @override
  State<FloatingAnim> createState() => _FloatingAnimState();
}

class _FloatingAnimState extends State<FloatingAnim>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: Duration(milliseconds: widget.periodMs))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) => Transform.translate(
          offset: Offset(0,
              -widget.distance * Curves.easeInOut.transform(_c.value)),
          child: child,
        ),
      );
}

/// Efek "bounce" sekali jalan setiap [trigger] berubah (mis. qty keranjang).
class BounceOnChange extends StatefulWidget {
  const BounceOnChange({required this.trigger, required this.child, super.key});
  final Object? trigger;
  final Widget child;

  @override
  State<BounceOnChange> createState() => _BounceOnChangeState();
}

class _BounceOnChangeState extends State<BounceOnChange>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 420));
  }

  @override
  void didUpdateWidget(covariant BounceOnChange old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final t = _c.value;
          final s = 1 + math.sin(t * math.pi) * .22 * (1 - t);
          return Transform.scale(scale: s, child: child);
        },
      );
}

/// Ikon centang yang tergambar (untuk dialog sukses transaksi).
class AnimatedCheck extends StatefulWidget {
  const AnimatedCheck(
      {this.size = 84, this.color = AppColors.success, super.key});
  final double size;
  final Color color;

  @override
  State<AnimatedCheck> createState() => _AnimatedCheckState();
}

class _AnimatedCheckState extends State<AnimatedCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final circle = Curves.easeOutBack
              .transform((_c.value / .55).clamp(0.0, 1.0));
          final tick = Curves.easeOutCubic
              .transform(((_c.value - .4) / .6).clamp(0.0, 1.0));
          return Transform.scale(
            scale: circle,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGradients.of(widget.color),
                boxShadow: AppShadows.glow(widget.color, strength: 1.2),
              ),
              child: CustomPaint(painter: _CheckPainter(tick)),
            ),
          );
        },
      );
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Offset(size.width * .29, size.height * .52);
    final p2 = Offset(size.width * .44, size.height * .66);
    final p3 = Offset(size.width * .72, size.height * .38);
    final path = Path()..moveTo(p1.dx, p1.dy);
    final first = (progress / .4).clamp(0.0, 1.0);
    path.lineTo(p1.dx + (p2.dx - p1.dx) * first, p1.dy + (p2.dy - p1.dy) * first);
    if (progress > .4) {
      final second = ((progress - .4) / .6).clamp(0.0, 1.0);
      path.lineTo(
          p2.dx + (p3.dx - p2.dx) * second, p2.dy + (p3.dy - p2.dy) * second);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .075
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) => old.progress != progress;
}
