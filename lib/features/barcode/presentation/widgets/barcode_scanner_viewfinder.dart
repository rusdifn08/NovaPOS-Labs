import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../domain/models/barcode_scan_result.dart';
import 'barcode_laser_line.dart';

/// Viewfinder optik untuk pembacaan barcode 1D retail (EAN-13, EAN-8, UPC, Code 128).
/// Menampilkan reticle berbingkai neon, pemandu laser sweep animasi, toggle senter/flash,
/// tombol mirror kamera, serta opsi input manual bila barcode rusak atau buram.
class BarcodeScannerViewfinder extends StatefulWidget {
  const BarcodeScannerViewfinder({
    required this.onBarcodeDetected,
    this.laserColor = const Color(0xFFEF4444),
    this.instruction = 'Arahkan laser merah tepat ke garis barcode produk retail',
    this.onManualEntryRequested,
    super.key,
  });

  final ValueChanged<BarcodeScanResult> onBarcodeDetected;
  final Color laserColor;
  final String instruction;
  final VoidCallback? onManualEntryRequested;

  @override
  State<BarcodeScannerViewfinder> createState() =>
      _BarcodeScannerViewfinderState();
}

class _BarcodeScannerViewfinderState extends State<BarcodeScannerViewfinder>
    with SingleTickerProviderStateMixin {
  late final MobileScannerController _controller;
  late final AnimationController _laserAnim;
  bool _isTorchOn = false;
  bool _isMirrored = false;
  bool _isCameraReady = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    _laserAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _initController();
  }

  void _initController() {
    try {
      _controller = MobileScannerController(
        formats: const [
          BarcodeFormat.ean13,
          BarcodeFormat.ean8,
          BarcodeFormat.upcA,
          BarcodeFormat.upcE,
          BarcodeFormat.code128,
          BarcodeFormat.code39,
          BarcodeFormat.qrCode,
        ],
        detectionSpeed: DetectionSpeed.normal,
        facing: CameraFacing.back,
        autoStart: true,
      );
      _isCameraReady = true;
    } catch (e) {
      _initError = e.toString();
      _isCameraReady = false;
    }
  }

  @override
  void dispose() {
    _laserAnim.dispose();
    if (_isCameraReady) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleDetect(BarcodeCapture capture) {
    if (capture.barcodes.isEmpty) return;
    final first = capture.barcodes.first;
    final raw = first.rawValue;
    if (raw == null || raw.trim().isEmpty) return;

    final result = BarcodeScanResult.fromRaw(
      rawCode: raw.trim(),
      format: first.format,
    );
    widget.onBarcodeDetected(result);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Reticle 1D Barcode (Rasio horizontal lebar khas barcode kemasan FMCG)
        final w = math.min(constraints.maxWidth * 0.82, 420.0);
        final h = math.min(w * 0.52, 220.0);
        final reticleRect = Rect.fromCenter(
          center: Offset(constraints.maxWidth / 2, constraints.maxHeight / 2 - 16),
          width: w,
          height: h,
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            // 1. Camera Feed / Mock Fallback
            if (_isCameraReady && _initError == null)
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(_isMirrored ? math.pi : 0),
                child: MobileScanner(
                  controller: _controller,
                  onDetect: _handleDetect,
                ),
              )
            else
              _buildCameraPlaceholder(),

            // 2. Dark Mask with Cutout Reticle
            CustomPaint(
              painter: _ViewfinderMaskPainter(reticleRect: reticleRect),
              size: Size.infinite,
            ),

            // 3. Neon Reticle Corners & Frame
            CustomPaint(
              painter: _ReticleFramePainter(
                rect: reticleRect,
                accentColor: widget.laserColor,
              ),
              size: Size.infinite,
            ),

            // 4. Oscillating Laser Scan Line
            AnimatedBuilder(
              animation: _laserAnim,
              builder: (context, _) => BarcodeLaserLine(
                animationValue: _laserAnim.value,
                color: widget.laserColor,
                boxRect: reticleRect,
              ),
            ),

            // 5. Top Controls (Torch, Mirror, Camera)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(200),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.center_focus_strong_rounded,
                            color: Color(0xFF38BDF8), size: 16),
                        SizedBox(width: 6),
                        Text(
                          'EAN-13 GS1 READY',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Torch Button
                  _CircleControlButton(
                    icon: _isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    tooltip: 'Senter / Flash',
                    color: _isTorchOn ? const Color(0xFFFACC15) : Colors.white,
                    bgColor: _isTorchOn
                        ? const Color(0xFF854D0E).withAlpha(220)
                        : Colors.black.withAlpha(200),
                    onTap: () async {
                      if (_isCameraReady) {
                        try {
                          await _controller.toggleTorch();
                          setState(() => _isTorchOn = !_isTorchOn);
                        } catch (_) {}
                      }
                    },
                  ),
                  const SizedBox(width: 8),

                  // Mirror Toggle Button
                  _CircleControlButton(
                    icon: Icons.flip_rounded,
                    tooltip: 'Cermin / Mirror Kamera',
                    color: _isMirrored ? const Color(0xFF38BDF8) : Colors.white,
                    bgColor: Colors.black.withAlpha(200),
                    onTap: () => setState(() => _isMirrored = !_isMirrored),
                  ),
                  const SizedBox(width: 8),

                  // Switch Camera
                  _CircleControlButton(
                    icon: Icons.cameraswitch_rounded,
                    tooltip: 'Ganti Kamera Depan/Belakang',
                    color: Colors.white,
                    bgColor: Colors.black.withAlpha(200),
                    onTap: () async {
                      if (_isCameraReady) {
                        try {
                          await _controller.switchCamera();
                        } catch (_) {}
                      }
                    },
                  ),
                ],
              ),
            ),

            // 6. Bottom Helper Instruction & Manual Button
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(210),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      widget.instruction,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (widget.onManualEntryRequested != null) ...[
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: widget.onManualEntryRequested,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E293B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Color(0xFF475569)),
                        ),
                      ),
                      icon: const Icon(Icons.keyboard_alt_outlined, size: 18),
                      label: const Text(
                        'Ketik Nomor Barcode Manual',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCameraPlaceholder() {
    return Container(
      color: const Color(0xFF0F172A),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.barcode_reader, size: 48, color: Colors.blueGrey.shade400),
          const SizedBox(height: 12),
          const Text(
            'Kamera Scanner Siap Digunakan',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _initError ?? 'Arahkan barcode produk retail ke kamera',
            style: TextStyle(color: Colors.blueGrey.shade300, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _CircleControlButton extends StatelessWidget {
  const _CircleControlButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Colors.white24, width: 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: color, size: 20),
          ),
        ),
      ),
    );
  }
}

/// Masking gelap di sekeliling jendela target reticle
class _ViewfinderMaskPainter extends CustomPainter {
  const _ViewfinderMaskPainter({required this.reticleRect});
  final Rect reticleRect;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = Colors.black.withAlpha(140);
    final full = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cutout = Path()
      ..addRRect(RRect.fromRectAndRadius(reticleRect, const Radius.circular(16)));

    final mask = Path.combine(PathOperation.difference, full, cutout);
    canvas.drawPath(mask, background);
  }

  @override
  bool shouldRepaint(_ViewfinderMaskPainter old) =>
      old.reticleRect != reticleRect;
}

/// Bingkai sudut neon reticle (L-shapes di 4 pojok)
class _ReticleFramePainter extends CustomPainter {
  const _ReticleFramePainter({
    required this.rect,
    required this.accentColor,
  });

  final Rect rect;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accentColor
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = accentColor.withAlpha(80)
      ..strokeWidth = 7.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const arm = 24.0;
    const r = 16.0;

    void drawCorner(Offset center, double startAngle) {
      final path = Path();
      // Draw smooth corner bracket
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);
    }

    // Top-Left
    final tl = Path()
      ..moveTo(rect.left, rect.top + arm)
      ..lineTo(rect.left, rect.top + r)
      ..arcToPoint(Offset(rect.left + r, rect.top),
          radius: const Radius.circular(r))
      ..lineTo(rect.left + arm, rect.top);
    canvas.drawPath(tl, glowPaint);
    canvas.drawPath(tl, paint);

    // Top-Right
    final tr = Path()
      ..moveTo(rect.right - arm, rect.top)
      ..lineTo(rect.right - r, rect.top)
      ..arcToPoint(Offset(rect.right, rect.top + r),
          radius: const Radius.circular(r))
      ..lineTo(rect.right, rect.top + arm);
    canvas.drawPath(tr, glowPaint);
    canvas.drawPath(tr, paint);

    // Bottom-Left
    final bl = Path()
      ..moveTo(rect.left, rect.bottom - arm)
      ..lineTo(rect.left, rect.bottom - r)
      ..arcToPoint(Offset(rect.left + r, rect.bottom),
          radius: const Radius.circular(r))
      ..lineTo(rect.left + arm, rect.bottom);
    canvas.drawPath(bl, glowPaint);
    canvas.drawPath(bl, paint);

    // Bottom-Right
    final br = Path()
      ..moveTo(rect.right - arm, rect.bottom)
      ..lineTo(rect.right - r, rect.bottom)
      ..arcToPoint(Offset(rect.right, rect.bottom - r),
          radius: const Radius.circular(r))
      ..lineTo(rect.right, rect.bottom - arm);
    canvas.drawPath(br, glowPaint);
    canvas.drawPath(br, paint);
  }

  @override
  bool shouldRepaint(_ReticleFramePainter old) =>
      old.rect != rect || old.accentColor != accentColor;
}
