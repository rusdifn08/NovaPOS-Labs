import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/models/barcode_scan_result.dart';
import '../../domain/models/retail_product_metadata.dart';
import '../../domain/services/barcode_beep_service.dart';
import '../../domain/services/indonesian_retail_barcode_database.dart';
import '../../../pos/domain/entities/product.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../widgets/barcode_format_badge.dart';
import '../widgets/barcode_scanner_viewfinder.dart';
import 'add_product_with_barcode_dialog.dart';

/// Item dalam keranjang sementara kasir barcode
class _CashierScannedItem {
  _CashierScannedItem({
    required this.product,
    this.quantity = 1,
    required this.lastScannedAt,
  });

  final Product product;
  int quantity;
  DateTime lastScannedAt;
}

/// Dialog Scanner Barcode Kasir Retail Supermarket (EAN-13, EAN-8, UPC-A).
/// Dirancang untuk proses checkout kasir kilat: scan langsung masuk ke keranjang,
/// feedback audio 'BEEP' otentik, debounce otomatis, serta prompt instan pendaftaran
/// produk baru jika barcode belum ada di katalog toko.
class CashierBarcodeScannerDialog extends StatefulWidget {
  const CashierBarcodeScannerDialog({
    required this.catalog,
    required this.onAddToCart,
    required this.onProductAddedToCatalog,
    super.key,
  });

  final List<Product> catalog;
  final ValueChanged<Product> onAddToCart;
  final ValueChanged<Product> onProductAddedToCatalog;

  static Future<void> show({
    required BuildContext context,
    required List<Product> catalog,
    required ValueChanged<Product> onAddToCart,
    required ValueChanged<Product> onProductAddedToCatalog,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => CashierBarcodeScannerDialog(
        catalog: catalog,
        onAddToCart: onAddToCart,
        onProductAddedToCatalog: onProductAddedToCatalog,
      ),
    );
  }

  @override
  State<CashierBarcodeScannerDialog> createState() =>
      _CashierBarcodeScannerDialogState();
}

class _CashierBarcodeScannerDialogState
    extends State<CashierBarcodeScannerDialog> {
  final Map<String, _CashierScannedItem> _sessionCart = {};
  String? _lastScannedCode;
  DateTime? _lastScannedTime;
  String? _bannerNotification;
  Timer? _bannerTimer;
  bool _isProcessingUnknown = false;

  int get _totalItems =>
      _sessionCart.values.fold(0, (acc, item) => acc + item.quantity);

  int get _totalAmount => _sessionCart.values
      .fold(0, (acc, item) => acc + (item.product.price * item.quantity));

  void _onBarcodeDetected(BarcodeScanResult scan) {
    if (_isProcessingUnknown) return;

    final now = DateTime.now();
    final code = scan.rawCode;

    // Debounce scan identik: cegah scan 10x dalam 1.2 detik saat barcode diam di depan kamera
    if (_lastScannedCode == code && _lastScannedTime != null) {
      if (now.difference(_lastScannedTime!).inMilliseconds < 1200) {
        return;
      }
    }

    _lastScannedCode = code;
    _lastScannedTime = now;

    // 1. Cari produk di katalog toko yang sedang aktif
    final matchedProduct = _findInCatalog(code);

    if (matchedProduct != null) {
      _processCatalogItemHit(matchedProduct, scan);
    } else {
      _processUnregisteredBarcode(scan);
    }
  }

  Product? _findInCatalog(String code) {
    final clean = code.replaceAll(RegExp(r'[^0-9]'), '');
    for (final p in widget.catalog) {
      final pBarcode = p.barcode.replaceAll(RegExp(r'[^0-9]'), '');
      if (pBarcode.isNotEmpty && pBarcode == clean) return p;
      if (p.sku.toLowerCase() == code.toLowerCase()) return p;
    }
    return null;
  }

  void _processCatalogItemHit(Product product, BarcodeScanResult scan) {
    BarcodeBeepService.playScanBeep();

    // Tambah ke keranjang global POS
    widget.onAddToCart(product);

    // Tambah ke keranjang sesi dialog
    setState(() {
      final existing = _sessionCart[product.id];
      if (existing != null) {
        existing.quantity += 1;
        existing.lastScannedAt = DateTime.now();
      } else {
        _sessionCart[product.id] = _CashierScannedItem(
          product: product,
          quantity: 1,
          lastScannedAt: DateTime.now(),
        );
      }
      _showBanner(
        '✓ ${product.name} (+1) · ${formatRupiah(product.price)}',
        isSuccess: true,
      );
    });
  }

  void _processUnregisteredBarcode(BarcodeScanResult scan) async {
    BarcodeBeepService.playErrorBeep();
    _isProcessingUnknown = true;

    // Cek apakah ada di master database retail Indonesia
    final meta =
        IndonesianRetailBarcodeDatabase.findByBarcode(scan.rawCode);

    final action = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF334155)),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.help_outline_rounded,
                  color: Color(0xFFFBBF24), size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Barcode Belum Terdaftar',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BarcodeFormatBadge(scanResult: scan),
            const SizedBox(height: 12),
            Text(
              'Nomor: ${scan.formattedCode}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 8),
            if (meta != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF064E3B).withAlpha(120),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF10B981)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '💡 Terdeteksi di Database Retail Indonesia:',
                      style: TextStyle(
                        color: Color(0xFF6EE7B7),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meta.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      'Merek: ${meta.brand} · HET: ${formatRupiah(meta.defaultPrice)}',
                      style: const TextStyle(
                        color: Color(0xFFA7F3D0),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            const Text(
              'Ingin mendaftarkan produk ini ke katalog toko sekarang dan memasukkannya ke keranjang?',
              style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('cancel'),
            child: const Text('Abaikan',
                style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(ctx).pop('register'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: const Text(
              'Daftarkan Produk Baru',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    if (action == 'register' && mounted) {
      final newProduct = await AddProductWithBarcodeDialog.show(
        context: context,
        initialBarcode: scan.rawCode,
        initialMetadata: meta,
      );

      if (newProduct != null && mounted) {
        widget.onProductAddedToCatalog(newProduct);
        _processCatalogItemHit(newProduct, scan);
      }
    }

    _isProcessingUnknown = false;
  }

  void _showBanner(String message, {bool isSuccess = true}) {
    _bannerTimer?.cancel();
    setState(() => _bannerNotification = message);
    _bannerTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _bannerNotification = null);
    });
  }

  void _openManualEntry() async {
    final textCtrl = TextEditingController();
    final entered = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF334155)),
        ),
        title: const Text(
          'Input Barcode Manual',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
        ),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          style: const TextStyle(
              color: Colors.white, fontFamily: 'monospace', fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Ketik 13 digit barcode...',
            hintStyle: const TextStyle(color: Color(0xFF64748B)),
            filled: true,
            fillColor: const Color(0xFF1E293B),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF475569)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal',
                style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(textCtrl.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF38BDF8),
              foregroundColor: Colors.black,
            ),
            child: const Text('Scan & Masukkan',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );

    if (entered != null && entered.isNotEmpty) {
      final scanResult = BarcodeScanResult.fromRaw(rawCode: entered);
      _onBarcodeDetected(scanResult);
    }
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: Container(
        width: 1040,
        height: 680,
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF334155), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(200),
              blurRadius: 36,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),

            // Content Area (Split Screen)
            Expanded(
              child: Row(
                children: [
                  // Left Side: Live Scanned Cart
                  Expanded(
                    flex: 4,
                    child: _buildCartSessionPanel(),
                  ),

                  // Divider
                  const VerticalDivider(
                    color: Color(0xFF334155),
                    width: 1,
                    thickness: 1,
                  ),

                  // Right Side: Viewfinder Scanner
                  Expanded(
                    flex: 6,
                    child: _buildScannerPanel(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(21)),
        border: Border(bottom: BorderSide(color: Color(0xFF334155))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.qr_code_scanner_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kasir Barcode Scanner (Retail EAN-13)',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              Text(
                'Arahkan barcode produk ke kamera · Otomatis masuk ke keranjang kasir',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
              ),
            ],
          ),
          const Spacer(),

          // Manual Entry Button
          OutlinedButton.icon(
            onPressed: _openManualEntry,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF475569)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.keyboard_alt_outlined, size: 16),
            label: const Text('Ketik Barcode',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ),
          const SizedBox(width: 10),

          // Close / Done Button
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Selesai Scan',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildCartSessionPanel() {
    final items = _sessionCart.values.toList()
      ..sort((a, b) => b.lastScannedAt.compareTo(a.lastScannedAt));

    return Column(
      children: [
        // Header Keranjang
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Color(0xFF162032),
            border: Border(bottom: BorderSide(color: Color(0xFF334155))),
          ),
          child: Row(
            children: [
              const Icon(Icons.shopping_cart_outlined,
                  color: Color(0xFF38BDF8), size: 18),
              const SizedBox(width: 8),
              Text(
                'Keranjang Belanja ($_totalItems Item)',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),

        // List Item
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.barcode_reader,
                          size: 48, color: Colors.blueGrey.shade600),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada produk discan',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Scan barcode di samping untuk menambah item',
                        style:
                            TextStyle(color: Color(0xFF64748B), fontSize: 11),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${formatRupiah(item.product.price)} · Barcode: ${item.product.barcode}',
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F766E).withAlpha(120),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFF14B8A6)),
                            ),
                            child: Text(
                              '${item.quantity}x',
                              style: const TextStyle(
                                color: Color(0xFF2DD4BF),
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),

        // Bottom Total Summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFF162032),
            border: Border(top: BorderSide(color: Color(0xFF334155))),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Pembelian',
                      style:
                          TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                  Text(
                    formatRupiah(_totalAmount),
                    style: const TextStyle(
                      color: Color(0xFF34D399),
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.shopping_cart_checkout_rounded,
                    size: 16),
                label: const Text('Lanjut Bayar',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScannerPanel() {
    return Stack(
      children: [
        BarcodeScannerViewfinder(
          onBarcodeDetected: _onBarcodeDetected,
          laserColor: const Color(0xFFEF4444),
          instruction: 'Arahkan laser merah tepat ke barcode produk supermarket',
          onManualEntryRequested: _openManualEntry,
        ),

        // Toast Notifikasi Hasil Scan
        if (_bannerNotification != null)
          Positioned(
            top: 70,
            left: 20,
            right: 20,
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _bannerNotification != null ? 1.0 : 0.0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF064E3B).withAlpha(240),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF10B981), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(120),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: Color(0xFF34D399), size: 18),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _bannerNotification!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
