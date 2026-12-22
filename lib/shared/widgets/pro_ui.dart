import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../animations/motion.dart';

export '../animations/motion.dart';

/// Animasi masuk dialog: fade + scale + slide halus (dipakai oleh ProDialog).
class _AnimatedDialog extends StatefulWidget {
  const _AnimatedDialog({required this.child});
  final Widget child;

  @override
  State<_AnimatedDialog> createState() => _AnimatedDialogState();
}

class _AnimatedDialogState extends State<_AnimatedDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween(begin: 0.9, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _slide = Tween(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: ScaleTransition(scale: _scale, child: widget.child),
        ),
      );
}

/// Kartu standar dengan hover lift, glow aksen, border bercahaya & press scale.
class HoverCard extends StatefulWidget {
  const HoverCard({
    required this.child,
    this.onTap,
    this.padding,
    this.accent = AppColors.brand,
    this.radius = 20,
    this.color = Colors.white,
    this.lift = 4,
    super.key,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final Color accent;
  final double radius;
  final Color color;
  final double lift;

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool hovering = false;
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null;
    final active = hovering;
    return MouseRegion(
      cursor: interactive ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: interactive ? (_) => setState(() => pressed = true) : null,
        onTapUp: interactive ? (_) => setState(() => pressed = false) : null,
        onTapCancel: interactive ? () => setState(() => pressed = false) : null,
        child: AnimatedScale(
          scale: pressed ? .98 : 1,
          duration: AppMotion.fast,
          child: AnimatedContainer(
            duration: AppMotion.medium,
            curve: AppMotion.emphasized,
            transform:
                Matrix4.translationValues(0, active ? -widget.lift : 0, 0),
            padding: widget.padding,
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(widget.radius),
              border: Border.all(
                color: active ? widget.accent.withAlpha(90) : AppColors.line,
                width: active ? 1.3 : 1,
              ),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: widget.accent.withAlpha(30),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                      BoxShadow(
                        color: AppColors.navy.withAlpha(10),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : AppShadows.e1,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Wadah ikon berwarna; `filled` memakai gradasi + glow.
class IconBadge extends StatelessWidget {
  const IconBadge({
    required this.icon,
    this.color = AppColors.brand,
    this.size = 44,
    this.filled = false,
    this.iconSize,
    super.key,
  });
  final IconData icon;
  final Color color;
  final double size;
  final bool filled;
  final double? iconSize;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: filled ? AppGradients.of(color) : null,
          color: filled ? null : color.withAlpha(24),
          borderRadius: BorderRadius.circular(size * .32),
          boxShadow: filled ? AppShadows.glow(color, strength: .55) : null,
        ),
        child: Icon(icon,
            color: filled ? Colors.white : color, size: iconSize ?? size * .48),
      );
}

/// Kartu metrik KPI dengan ikon gradasi, angka animasi, micro-sparkline & chip tren.
class MetricCard extends StatelessWidget {
  const MetricCard({
    required this.label,
    required this.value,
    this.icon = Icons.insights_rounded,
    required this.color,
    this.change,
    this.numericValue,
    this.format,
    this.trendUp = true,
    this.customIcon,
    this.subtitle,
    this.sparklineData,
    this.onTap,
    super.key,
  });

  final String label, value;
  final IconData icon;
  final Color color;
  final String? change;
  final num? numericValue;
  final String Function(num v)? format;
  final bool trendUp;
  final Widget? customIcon;
  final String? subtitle;
  final List<double>? sparklineData;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => HoverCard(
        accent: color,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Stack(children: [
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withAlpha(10),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Row: Icon on left, Trend pill & detail arrow on right
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  customIcon ??
                      IconBadge(icon: icon, color: color, size: 34, filled: true),
                  if (change != null) ...[
                    const SizedBox(width: 6),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: (trendUp ? AppColors.success : AppColors.warning)
                                .withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: (trendUp ? AppColors.success : AppColors.warning)
                                  .withAlpha(60),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                trendUp
                                    ? Icons.trending_up_rounded
                                    : Icons.priority_high_rounded,
                                size: 11,
                                color: trendUp
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  change!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: trendUp
                                        ? AppColors.success
                                        : AppColors.warning,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        size: 10, color: AppColors.muted),
                  ],
                ],
              ),

              // 2. Middle Row: Flexible Micro-sparkline to eliminate blank space without overflow
              if (sparklineData != null && sparklineData!.isNotEmpty)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: CustomPaint(
                      painter: _MicroSparklinePainter(
                        data: sparklineData!,
                        color: color,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                )
              else
                const Spacer(),

              // 3. Bottom Row: Label, Big Value, and Subtitle
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: numericValue != null && format != null
                        ? AnimatedCount(
                            value: numericValue!,
                            format: format!,
                            style: _valueStyle,
                          )
                        : Text(value, style: _valueStyle),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ]),
      );

  static const _valueStyle = TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
      letterSpacing: -.3);
}

class _MicroSparklinePainter extends CustomPainter {
  _MicroSparklinePainter({required this.data, required this.color});
  final List<double> data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    double minVal = data.first;
    double maxVal = data.first;
    for (final v in data) {
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }
    final range = (maxVal - minVal).abs() == 0 ? 1.0 : (maxVal - minVal);

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final normalized = (data[i] - minVal) / range;
      final y = size.height - (normalized * (size.height - 4)) - 2;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withAlpha(45), color.withAlpha(0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = color.withAlpha(190)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _MicroSparklinePainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.color != color;
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(
      {required this.title, this.subtitle, this.action, this.icon, super.key});
  final String title;
  final String? subtitle;
  final Widget? action;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Row(children: [
        if (icon != null) ...[
          IconBadge(icon: icon!, size: 34, color: AppColors.brand),
          const SizedBox(width: 10),
        ] else ...[
          Container(
            width: 4,
            height: subtitle != null ? 32 : 20,
            decoration: BoxDecoration(
              gradient: AppGradients.brand,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.2)),
          if (subtitle != null)
            Text(subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        ])),
        if (action != null) action!,
      ]);
}

/// Dialog standar aplikasi untuk form, konfirmasi, dan proses pembayaran.
/// Menyatukan spacing, warna, radius, dan hierarki aksi seluruh popup.
class ProDialog extends StatelessWidget {
  const ProDialog({
    required this.title,
    required this.content,
    required this.actions,
    this.icon = Icons.auto_awesome_rounded,
    this.accent = AppColors.brand,
    this.subtitle,
    this.maxWidth = 460,
    super.key,
  });

  final Widget title;
  final Widget content;
  final List<Widget> actions;
  final IconData icon;
  final Color accent;
  final String? subtitle;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return _AnimatedDialog(
      child: _buildContent(width),
    );
  }

  Widget _buildContent(double width) => Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: width < 420 ? 14 : 28,
          vertical: 24,
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Material(
            color: Colors.white,
            elevation: 24,
            shadowColor: AppColors.navy.withAlpha(60),
            borderRadius: BorderRadius.circular(26),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              // Aksen gradasi lembut di bagian atas dialog.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 96,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [accent.withAlpha(26), accent.withAlpha(0)],
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconBadge(
                            icon: icon, color: accent, size: 48, filled: true),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DefaultTextStyle(
                                  style: const TextStyle(
                                    fontFamily: kFontFamily,
                                    color: AppColors.ink,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -.3,
                                  ),
                                  child: title,
                                ),
                                if (subtitle != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    subtitle!,
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    content,
                    const SizedBox(height: 22),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 8,
                      children: actions,
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      );
}

/// Pil status kecil dengan ikon / titik berdenyut.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    this.color = AppColors.success,
    this.icon,
    this.pulse = false,
    this.dense = false,
    super.key,
  });
  final String label;
  final Color color;
  final IconData? icon;
  final bool pulse;
  final bool dense;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(
            horizontal: dense ? 8 : 11, vertical: dense ? 3 : 6),
        decoration: BoxDecoration(
          color: color.withAlpha(22),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color.withAlpha(55)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (pulse)
            PulseDot(color: color, size: dense ? 5 : 6)
          else if (icon != null)
            Icon(icon, size: dense ? 12 : 14, color: color),
          if (pulse || icon != null) SizedBox(width: pulse ? 2 : 5),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: dense ? 10 : 11.5,
                  fontWeight: FontWeight.w700)),
        ]),
      );
}

/// Kolom pencarian dengan glow saat fokus dan slot aksi di kanan.
class ProSearchField extends StatefulWidget {
  const ProSearchField({
    required this.controller,
    this.hint = 'Cari…',
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.focusNode,
    super.key,
  });
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;
  final FocusNode? focusNode;

  @override
  State<ProSearchField> createState() => _ProSearchFieldState();
}

class _ProSearchFieldState extends State<ProSearchField> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: AppMotion.medium,
        curve: AppMotion.emphasized,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: _focused ? AppColors.brand : AppColors.line,
              width: _focused ? 1.6 : 1),
          boxShadow: _focused
              ? [
                  BoxShadow(
                      color: AppColors.brand.withAlpha(36),
                      blurRadius: 18,
                      spreadRadius: 1)
                ]
              : AppShadows.e1,
        ),
        child: Row(children: [
          const SizedBox(width: 14),
          AnimatedSwitcher(
            duration: AppMotion.fast,
            child: Icon(Icons.search_rounded,
                key: ValueKey(_focused),
                color: _focused ? AppColors.brand : AppColors.subtle,
                size: 21),
          ),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: widget.hint,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
              ),
            ),
          ),
          if (widget.controller.text.isNotEmpty)
            IconButton(
              tooltip: 'Bersihkan',
              icon: const Icon(Icons.close_rounded,
                  size: 18, color: AppColors.subtle),
              onPressed: () {
                widget.controller.clear();
                widget.onChanged?.call('');
              },
            ),
          if (widget.trailing != null)
            Padding(
                padding: const EdgeInsets.only(right: 6),
                child: widget.trailing!),
        ]),
      );
}

/// Chip filter beranimasi (gradasi saat aktif).
class ProFilterChip extends StatelessWidget {
  const ProFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.count,
    this.color = AppColors.brand,
    super.key,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final int? count;
  final Color color;

  @override
  Widget build(BuildContext context) => PressableScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.emphasized,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? AppGradients.of(color) : null,
            color: selected ? null : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border:
                Border.all(color: selected ? Colors.transparent : AppColors.line),
            boxShadow: selected
                ? AppShadows.glow(color, strength: .5)
                : AppShadows.e1,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 15, color: selected ? Colors.white : AppColors.muted),
              const SizedBox(width: 6),
            ],
            Text(label,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.inkSoft)),
            if (count != null) ...[
              const SizedBox(width: 6),
              AnimatedContainer(
                duration: AppMotion.medium,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withAlpha(60)
                      : AppColors.lineSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('$count',
                    style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : AppColors.muted)),
              ),
            ],
          ]),
        ),
      );
}

/// Ilustrasi kosong yang mengambang + pesan + aksi opsional.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.color = AppColors.brand,
    super.key,
  });
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  final Color color;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            FloatingAnim(
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    color.withAlpha(46),
                    color.withAlpha(6),
                  ]),
                ),
                child: Center(
                    child: IconBadge(
                        icon: icon, color: color, size: 54, filled: true)),
              ),
            ),
            const SizedBox(height: 14),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            if (message != null) ...[
              const SizedBox(height: 4),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
            ],
            if (action != null) ...[const SizedBox(height: 14), action!],
          ]),
        ),
      );
}

/// Tombol CTA gradasi dengan kilau hover, press scale & state loading.
class GradientButton extends StatefulWidget {
  const GradientButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradient = AppGradients.brand,
    this.expanded = false,
    this.loading = false,
    this.height = 50,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Gradient gradient;
  final bool expanded;
  final bool loading;
  final double height;

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.loading;
    final content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading)
          const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2.2, color: Colors.white))
        else if (widget.icon != null)
          Icon(widget.icon, color: Colors.white, size: 19),
        if (widget.loading || widget.icon != null) const SizedBox(width: 9),
        Flexible(
          child: Text(widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  letterSpacing: .1)),
        ),
      ],
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: PressableScale(
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedOpacity(
          duration: AppMotion.fast,
          opacity: enabled ? 1 : .45,
          child: AnimatedContainer(
            duration: AppMotion.medium,
            curve: AppMotion.emphasized,
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              gradient: widget.gradient,
              borderRadius: BorderRadius.circular(15),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: AppColors.brand.withAlpha(_hover ? 95 : 60),
                        blurRadius: _hover ? 26 : 16,
                        offset: Offset(0, _hover ? 12 : 7),
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: ShimmerSweep(
                enabled: _hover && enabled,
                duration: const Duration(milliseconds: 1100),
                child: Center(child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bar progres beranimasi (level stok, target, dll).
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    required this.value,
    this.color = AppColors.brand,
    this.height = 7,
    super.key,
  });
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Container(
          height: height,
          color: AppColors.lineSoft,
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0, 1)),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => FractionallySizedBox(
              widthFactor: v,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppGradients.of(color),
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Toast mengambang bergaya (ikon + warna semantik).
void showProToast(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_rounded,
  Color color = AppColors.success,
  SnackBarAction? action,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final width = MediaQuery.sizeOf(context).width;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      width: width > 640 ? 440 : null,
      duration: const Duration(milliseconds: 2600),
      action: action,
      content: Row(children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withAlpha(50),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
      ]),
    ));
}
