import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Koleksi Ikon Vektor SVG Khusus & Unik Supernova POS.
/// Didesain dengan presisi geometris, dual-tone gradient, dan depth shading
/// yang eksklusif hanya untuk Supernova POS.

enum SupernovaIconType {
  revenue, // Omzet / Finansial
  transactions, // Total Transaksi / Struk Digital
  productsSold, // Produk Terjual / Tas Belanja Supermarket
  lowStock, // Stok Menipis / Kubus Gudang Peringatan
  cashIn, // Kas Masuk
  cashOut, // Kas Keluar
  receivable, // Piutang Pelanggan
  payable, // Hutang Supplier
  pettyCash, // Buku Kas Kecil
  warehouse, // Transfer Gudang / Lokasi
}

class SupernovaIcon extends StatelessWidget {
  const SupernovaIcon({
    required this.type,
    this.size = 28,
    this.color,
    this.secondaryColor,
    super.key,
  });

  final SupernovaIconType type;
  final double size;
  final Color? color;
  final Color? secondaryColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SupernovaIconPainter(
          type: type,
          primaryColor: color ?? _defaultPrimary(type),
          secondaryColor: secondaryColor ?? _defaultSecondary(type),
        ),
      ),
    );
  }

  Color _defaultPrimary(SupernovaIconType t) {
    switch (t) {
      case SupernovaIconType.revenue:
        return const Color(0xFF2563EB); // Royal Blue
      case SupernovaIconType.transactions:
        return const Color(0xFF8B5CF6); // Electric Violet
      case SupernovaIconType.productsSold:
        return const Color(0xFF06B6D4); // Cyan Ocean
      case SupernovaIconType.lowStock:
        return const Color(0xFFF59E0B); // Amber Warning
      case SupernovaIconType.cashIn:
        return const Color(0xFF10B981); // Emerald Green
      case SupernovaIconType.cashOut:
        return const Color(0xFFEF4444); // Crimson Red
      case SupernovaIconType.receivable:
        return const Color(0xFF3B82F6); // Sky Trust
      case SupernovaIconType.payable:
        return const Color(0xFFF97316); // Burnt Orange
      case SupernovaIconType.pettyCash:
        return const Color(0xFF6366F1); // Indigo
      case SupernovaIconType.warehouse:
        return const Color(0xFF14B8A6); // Teal
    }
  }

  Color _defaultSecondary(SupernovaIconType t) {
    switch (t) {
      case SupernovaIconType.revenue:
        return const Color(0xFF60A5FA);
      case SupernovaIconType.transactions:
        return const Color(0xFFA78BFA);
      case SupernovaIconType.productsSold:
        return const Color(0xFF67E8F9);
      case SupernovaIconType.lowStock:
        return const Color(0xFFFCD34D);
      case SupernovaIconType.cashIn:
        return const Color(0xFF34D399);
      case SupernovaIconType.cashOut:
        return const Color(0xFFF87171);
      case SupernovaIconType.receivable:
        return const Color(0xFF93C5FD);
      case SupernovaIconType.payable:
        return const Color(0xFFFDBA74);
      case SupernovaIconType.pettyCash:
        return const Color(0xFF818CF8);
      case SupernovaIconType.warehouse:
        return const Color(0xFF2DD4BF);
    }
  }
}

class _SupernovaIconPainter extends CustomPainter {
  _SupernovaIconPainter({
    required this.type,
    required this.primaryColor,
    required this.secondaryColor,
  });

  final SupernovaIconType type;
  final Color primaryColor;
  final Color secondaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    switch (type) {
      case SupernovaIconType.revenue:
        _drawRevenue(canvas, w, h);
        break;
      case SupernovaIconType.transactions:
        _drawTransactions(canvas, w, h);
        break;
      case SupernovaIconType.productsSold:
        _drawProductsSold(canvas, w, h);
        break;
      case SupernovaIconType.lowStock:
        _drawLowStock(canvas, w, h);
        break;
      case SupernovaIconType.cashIn:
        _drawCashIn(canvas, w, h);
        break;
      case SupernovaIconType.cashOut:
        _drawCashOut(canvas, w, h);
        break;
      case SupernovaIconType.receivable:
        _drawReceivable(canvas, w, h);
        break;
      case SupernovaIconType.payable:
        _drawPayable(canvas, w, h);
        break;
      case SupernovaIconType.pettyCash:
        _drawPettyCash(canvas, w, h);
        break;
      case SupernovaIconType.warehouse:
        _drawWarehouse(canvas, w, h);
        break;
    }
  }

  // 1. OMZET / REVENUE: Futuristic Wallet with floating coin & star
  void _drawRevenue(Canvas canvas, double w, double h) {
    final paintBody = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Dompet belakang
    final rrectBack = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.22, w * 0.76, h * 0.65),
      Radius.circular(w * 0.18),
    );
    canvas.drawRRect(rrectBack, paintBody);

    // Lipatan flap dompet
    final flapPath = Path()
      ..moveTo(w * 0.12, h * 0.38)
      ..lineTo(w * 0.65, h * 0.38)
      ..arcToPoint(
        Offset(w * 0.88, h * 0.52),
        radius: Radius.circular(w * 0.15),
      )
      ..lineTo(w * 0.88, h * 0.70)
      ..arcToPoint(
        Offset(w * 0.65, h * 0.84),
        radius: Radius.circular(w * 0.15),
      )
      ..lineTo(w * 0.12, h * 0.84)
      ..close();

    final flapPaint = Paint()
      ..color = Colors.white.withAlpha(50)
      ..style = PaintingStyle.fill;
    canvas.drawPath(flapPath, flapPaint);

    // Kancing dompet dengan kilau emas
    final coinPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
      ).createShader(Rect.fromLTWH(w * 0.66, h * 0.52, w * 0.18, h * 0.18));
    canvas.drawCircle(Offset(w * 0.74, h * 0.61), w * 0.08, coinPaint);

    final coinInner = Paint()..color = Colors.white.withAlpha(200);
    canvas.drawCircle(Offset(w * 0.74, h * 0.61), w * 0.035, coinInner);

    // Koin emas melayang di atas
    final floatingCoin = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFDE68A), Color(0xFFD97706)],
      ).createShader(Rect.fromLTWH(w * 0.40, h * 0.06, w * 0.28, h * 0.28));
    canvas.drawCircle(Offset(w * 0.54, h * 0.20), w * 0.14, floatingCoin);

    final rupiahSign = Paint()
      ..color = Colors.white
      ..strokeWidth = w * 0.03
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
        Offset(w * 0.50, h * 0.14), Offset(w * 0.50, h * 0.26), rupiahSign);
    canvas.drawLine(
        Offset(w * 0.50, h * 0.17), Offset(w * 0.58, h * 0.17), rupiahSign);
  }

  // 2. TOTAL TRANSAKSI: Smart Digital Receipt with Barcode & Checkmark
  void _drawTransactions(Canvas canvas, double w, double h) {
    final receiptPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final receiptPath = Path()
      ..moveTo(w * 0.18, h * 0.12)
      ..lineTo(w * 0.82, h * 0.12)
      ..lineTo(w * 0.82, h * 0.84)
      // Zigzag receipt cut at bottom
      ..lineTo(w * 0.74, h * 0.80)
      ..lineTo(w * 0.66, h * 0.84)
      ..lineTo(w * 0.58, h * 0.80)
      ..lineTo(w * 0.50, h * 0.84)
      ..lineTo(w * 0.42, h * 0.80)
      ..lineTo(w * 0.34, h * 0.84)
      ..lineTo(w * 0.26, h * 0.80)
      ..lineTo(w * 0.18, h * 0.84)
      ..close();

    canvas.drawPath(receiptPath, receiptPaint);

    // Barcode stripes
    final barPaint = Paint()
      ..color = Colors.white.withAlpha(220)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.28, h * 0.25, w * 0.44, h * 0.05),
            Radius.circular(w * 0.02)),
        barPaint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.28, h * 0.36, w * 0.32, h * 0.04),
            Radius.circular(w * 0.02)),
        barPaint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.28, h * 0.45, w * 0.44, h * 0.04),
            Radius.circular(w * 0.02)),
        barPaint);

    // Checkmark Badge di kanan bawah
    final badgePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.74, h * 0.68), w * 0.18, badgePaint);

    final checkPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final check = Path()
      ..moveTo(w * 0.66, h * 0.68)
      ..lineTo(w * 0.72, h * 0.74)
      ..lineTo(w * 0.82, h * 0.62);
    canvas.drawPath(check, checkPaint);
  }

  // 3. PRODUK TERJUAL: Supermarket Shopping Bag with retail items
  void _drawProductsSold(Canvas canvas, double w, double h) {
    // Tali Pegangan Tas
    final handlePaint = Paint()
      ..color = primaryColor
      ..strokeWidth = w * 0.06
      ..style = PaintingStyle.stroke;

    final handlePath = Path()
      ..moveTo(w * 0.35, h * 0.34)
      ..cubicTo(w * 0.35, h * 0.12, w * 0.65, h * 0.12, w * 0.65, h * 0.34);
    canvas.drawPath(handlePath, handlePaint);

    // Badan Tas Belanja
    final bagPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final bagPath = Path()
      ..moveTo(w * 0.18, h * 0.34)
      ..lineTo(w * 0.82, h * 0.34)
      ..lineTo(w * 0.76, h * 0.88)
      ..arcToPoint(
        Offset(w * 0.70, h * 0.92),
        radius: Radius.circular(w * 0.08),
      )
      ..lineTo(w * 0.30, h * 0.92)
      ..arcToPoint(
        Offset(w * 0.24, h * 0.88),
        radius: Radius.circular(w * 0.08),
      )
      ..close();

    canvas.drawPath(bagPath, bagPaint);

    // Simbol item di dalam tas (Bintang retail / FMCG glow)
    final starPaint = Paint()
      ..color = Colors.white.withAlpha(220)
      ..style = PaintingStyle.fill;

    final center = Offset(w * 0.50, h * 0.63);
    final starPath = Path();
    for (int i = 0; i < 8; i++) {
      final radius = i.isEven ? w * 0.14 : w * 0.06;
      final angle = (i * math.pi / 4) - (math.pi / 2);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, starPaint);
  }

  // 4. STOK MENIPIS: Warehouse 3D Crate with Glowing Warning
  void _drawLowStock(Canvas canvas, double w, double h) {
    // 3D Isometric Crate / Box
    final boxPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.18, w * 0.72, h * 0.68),
      Radius.circular(w * 0.16),
    );
    canvas.drawRRect(rrect, boxPaint);

    // Pita karton / packaging band
    final tapePaint = Paint()
      ..color = Colors.white.withAlpha(60)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(w * 0.14, h * 0.44, w * 0.72, h * 0.16), tapePaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.44, h * 0.18, w * 0.14, h * 0.68), tapePaint);

    // Badge Tanda Bahaya / Warning di depan
    final alertBg = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.74, h * 0.26), w * 0.18, alertBg);

    // Tanda Seru
    final exclamPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(w * 0.74, h * 0.18), Offset(w * 0.74, h * 0.26), exclamPaint);
    canvas.drawCircle(Offset(w * 0.74, h * 0.32), w * 0.025,
        Paint()..color = Colors.white);
  }

  // 5. KAS MASUK: Down-Arrow into money vault
  void _drawCashIn(Canvas canvas, double w, double h) {
    final basePaint = Paint()
      ..shader = LinearGradient(
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Dompet / wadah bawah
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.15, h * 0.48, w * 0.70, h * 0.42),
            Radius.circular(w * 0.12)),
        basePaint);

    // Panah masuk meluncur ke bawah
    final arrowPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
        Offset(w * 0.50, h * 0.12), Offset(w * 0.50, h * 0.56), arrowPaint);

    final arrowHead = Path()
      ..moveTo(w * 0.36, h * 0.42)
      ..lineTo(w * 0.50, h * 0.58)
      ..lineTo(w * 0.64, h * 0.42);
    canvas.drawPath(arrowHead, arrowPaint);
  }

  // 6. KAS KELUAR: Up-Arrow out of payment
  void _drawCashOut(Canvas canvas, double w, double h) {
    final basePaint = Paint()
      ..shader = LinearGradient(
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.15, h * 0.48, w * 0.70, h * 0.42),
            Radius.circular(w * 0.12)),
        basePaint);

    final arrowPaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
        Offset(w * 0.50, h * 0.60), Offset(w * 0.50, h * 0.16), arrowPaint);

    final arrowHead = Path()
      ..moveTo(w * 0.36, h * 0.30)
      ..lineTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.64, h * 0.30);
    canvas.drawPath(arrowHead, arrowPaint);
  }

  // 7. PIUTANG PELANGGAN: Handshake & Trust Ledger
  void _drawReceivable(Canvas canvas, double w, double h) {
    final bookPaint = Paint()
      ..shader = LinearGradient(
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final book = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.15, w * 0.64, h * 0.72),
      Radius.circular(w * 0.14),
    );
    canvas.drawRRect(book, bookPaint);

    // Garis buku piutang
    final linePaint = Paint()
      ..color = Colors.white.withAlpha(200)
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
        Offset(w * 0.32, h * 0.34), Offset(w * 0.68, h * 0.34), linePaint);
    canvas.drawLine(
        Offset(w * 0.32, h * 0.48), Offset(w * 0.56, h * 0.48), linePaint);

    // Koin Piutang
    final coin = Paint()..color = const Color(0xFFFBBF24);
    canvas.drawCircle(Offset(w * 0.62, h * 0.66), w * 0.12, coin);
  }

  // 8. HUTANG SUPPLIER: Logistics Lorry & Invoice Stamp
  void _drawPayable(Canvas canvas, double w, double h) {
    final truckPaint = Paint()
      ..shader = LinearGradient(
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Bak Truk
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.12, h * 0.28, w * 0.48, h * 0.44),
            Radius.circular(w * 0.08)),
        truckPaint);

    // Kepala Truk
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.62, h * 0.40, w * 0.26, h * 0.32),
            Radius.circular(w * 0.06)),
        truckPaint);

    // Roda Truk
    final wheelPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawCircle(Offset(w * 0.26, h * 0.76), w * 0.10, wheelPaint);
    canvas.drawCircle(Offset(w * 0.74, h * 0.76), w * 0.10, wheelPaint);
  }

  // 9. BUKU KAS KECIL: Register Scroll & Balance
  void _drawPettyCash(Canvas canvas, double w, double h) {
    final p = Paint()
      ..shader = LinearGradient(
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final base = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.15, h * 0.15, w * 0.70, h * 0.70),
      Radius.circular(w * 0.16),
    );
    canvas.drawRRect(base, p);

    // Kalender / Grid Kas
    final gridPaint = Paint()
      ..color = Colors.white.withAlpha(220)
      ..style = PaintingStyle.fill;

    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        canvas.drawCircle(
          Offset(w * (0.34 + c * 0.16), h * (0.36 + r * 0.16)),
          w * 0.035,
          gridPaint,
        );
      }
    }
  }

  // 10. WAREHOUSE / TRANSFER: Dual arrow warehouse loop
  void _drawWarehouse(Canvas canvas, double w, double h) {
    final p = Paint()
      ..shader = LinearGradient(
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    // Rak Gudang
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.14, h * 0.18, w * 0.72, h * 0.64),
            Radius.circular(w * 0.10)),
        p);

    // Sekat Rak
    final shelfLine = Paint()
      ..color = Colors.white.withAlpha(200)
      ..strokeWidth = w * 0.04;
    canvas.drawLine(
        Offset(w * 0.14, h * 0.50), Offset(w * 0.86, h * 0.50), shelfLine);
    canvas.drawLine(
        Offset(w * 0.50, h * 0.18), Offset(w * 0.50, h * 0.82), shelfLine);
  }

  @override
  bool shouldRepaint(covariant _SupernovaIconPainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.secondaryColor != secondaryColor;
}
