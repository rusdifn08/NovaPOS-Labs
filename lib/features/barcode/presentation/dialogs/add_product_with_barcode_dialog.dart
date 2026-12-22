import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/models/barcode_scan_result.dart';
import '../../domain/models/retail_product_metadata.dart';
import '../../domain/services/barcode_beep_service.dart';
import '../../domain/services/gs1_indonesia_validator.dart';
import '../../domain/services/indonesian_retail_barcode_database.dart';
import '../../../pos/domain/entities/product.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../widgets/barcode_format_badge.dart';
import '../widgets/barcode_scanner_viewfinder.dart';

/// Modal dialog profesional untuk mendaftarkan produk retail baru menggunakan barcode EAN-13 GS1.
/// Dilengkapi scanner kamera langsung, pendeteksi otomatis database retail FMCG Indonesia,
/// validasi checksum Modulo 10, serta pengisian otomatis nama, merek, kategori, dan estimasi harga.
class AddProductWithBarcodeDialog extends StatefulWidget {
  const AddProductWithBarcodeDialog({
    this.initialBarcode = '',
    this.initialMetadata,
    super.key,
  });

  final String initialBarcode;
  final RetailProductMetadata? initialMetadata;

  static Future<Product?> show({
    required BuildContext context,
    String initialBarcode = '',
    RetailProductMetadata? initialMetadata,
  }) {
    return showDialog<Product?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddProductWithBarcodeDialog(
        initialBarcode: initialBarcode,
        initialMetadata: initialMetadata,
      ),
    );
  }

  @override
  State<AddProductWithBarcodeDialog> createState() =>
      _AddProductWithBarcodeDialogState();
}

class _AddProductWithBarcodeDialogState
    extends State<AddProductWithBarcodeDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _skuCtrl;

  String _selectedCategory = 'Makanan';
  String _selectedUnit = 'pcs';
  bool _isScanningCamera = false;
  RetailProductMetadata? _matchedDbItem;
  BarcodeScanResult? _scanResult;

  static const List<String> _categories = [
    'Makanan',
    'Minuman',
    'Snack',
    'Sembako',
    'Kebersihan',
    'Rokok',
    'Elektronik',
    'Lainnya',
  ];

  static const List<String> _units = [
    'pcs',
    'bungkus',
    'botol',
    'kaleng',
    'kotak',
    'batang',
    'sachet',
    'pouch',
    'pack',
    'dus',
  ];

  @override
  void initState() {
    super.initState();
    _barcodeCtrl = TextEditingController(text: widget.initialBarcode);
    _nameCtrl = TextEditingController();
    _brandCtrl = TextEditingController();
    _priceCtrl = TextEditingController(text: '0');
    _costCtrl = TextEditingController(text: '0');
    _stockCtrl = TextEditingController(text: '24');
    _skuCtrl = TextEditingController();

    if (widget.initialMetadata != null) {
      _applyMetadata(widget.initialMetadata!);
    } else if (widget.initialBarcode.isNotEmpty) {
      _lookupBarcode(widget.initialBarcode);
    }
  }

  @override
  void dispose() {
    _barcodeCtrl.dispose();
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    _stockCtrl.dispose();
    _skuCtrl.dispose();
    super.dispose();
  }

  void _lookupBarcode(String barcode) {
    final clean = barcode.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.isEmpty) {
      setState(() {
        _scanResult = null;
        _matchedDbItem = null;
      });
      return;
    }

    final result = BarcodeScanResult.fromRaw(rawCode: clean);
    final dbItem = IndonesianRetailBarcodeDatabase.findByBarcode(clean);

    setState(() {
      _scanResult = result;
      _matchedDbItem = dbItem;
    });

    if (dbItem != null) {
      _applyMetadata(dbItem);
    } else if (_skuCtrl.text.isEmpty || _skuCtrl.text.startsWith('SKU-')) {
      _skuCtrl.text = 'SKU-$clean';
    }
  }

  void _applyMetadata(RetailProductMetadata meta) {
    setState(() {
      _matchedDbItem = meta;
      _barcodeCtrl.text = meta.barcode;
      _nameCtrl.text = meta.name;
      _brandCtrl.text = meta.brand;
      _priceCtrl.text = meta.defaultPrice.toString();
      _costCtrl.text = meta.defaultCost.toString();
      _skuCtrl.text = meta.effectiveSku;
      if (_categories.contains(meta.category)) {
        _selectedCategory = meta.category;
      }
      if (_units.contains(meta.unit)) {
        _selectedUnit = meta.unit;
      }
      _scanResult = BarcodeScanResult.fromRaw(rawCode: meta.barcode);
    });
  }

  void _onCameraScanned(BarcodeScanResult scan) {
    BarcodeBeepService.playScanBeep();
    setState(() {
      _isScanningCamera = false;
      _barcodeCtrl.text = scan.rawCode;
      _lookupBarcode(scan.rawCode);
    });
  }

  void _saveProduct() {
    if (!_formKey.currentState!.validate()) return;

    final barcode = _barcodeCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final brand = _brandCtrl.text.trim();
    final price = int.tryParse(_priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final stock = int.tryParse(_stockCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final sku = _skuCtrl.text.trim().isNotEmpty
        ? _skuCtrl.text.trim()
        : 'SKU-${barcode.isNotEmpty ? barcode : DateTime.now().millisecondsSinceEpoch}';

    final product = Product(
      id: 'prod-${barcode.isNotEmpty ? barcode : DateTime.now().millisecondsSinceEpoch}',
      name: name,
      category: _selectedCategory,
      price: price,
      stock: stock,
      barcode: barcode,
      brand: brand,
      unit: _selectedUnit,
      sku: sku,
    );

    BarcodeBeepService.playSuccessChime();
    Navigator.of(context).pop(product);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        width: 640,
        constraints: const BoxConstraints(maxHeight: 780),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A), // Slate 900
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF334155), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(160),
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Dialog
            _buildHeader(),

            // Body
            Flexible(
              child: _isScanningCamera
                  ? _buildCameraScannerSection()
                  : _buildFormSection(),
            ),

            // Footer Actions
            if (!_isScanningCamera) _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
        border: Border(bottom: BorderSide(color: Color(0xFF334155))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D9488), Color(0xFF059669)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.qr_code_scanner_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tambah Produk via Barcode Retail',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  _matchedDbItem != null
                      ? '✓ Terverifikasi Database Retail Indonesia'
                      : 'Standar EAN-13 GS1 Indonesia (899) & Internasional',
                  style: TextStyle(
                    color: _matchedDbItem != null
                        ? const Color(0xFF34D399)
                        : const Color(0xFF94A3B8),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: Colors.white70),
            tooltip: 'Tutup',
          ),
        ],
      ),
    );
  }

  Widget _buildCameraScannerSection() {
    return SizedBox(
      height: 480,
      child: Stack(
        children: [
          BarcodeScannerViewfinder(
            onBarcodeDetected: _onCameraScanned,
            laserColor: const Color(0xFF10B981),
            instruction:
                'Posisikan barcode produk retail ke dalam kotak viewfinder',
            onManualEntryRequested: () {
              setState(() => _isScanningCamera = false);
            },
          ),
          Positioned(
            top: 14,
            left: 14,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _isScanningCamera = false),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black.withAlpha(200),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: Colors.white24),
                ),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Kembali ke Form'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection() {
    return Form(
      key: _formKey,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          // Section Barcode Scanner Row
          _buildBarcodeFieldWithScanButton(),

          if (_scanResult != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                BarcodeFormatBadge(scanResult: _scanResult!),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _scanResult!.countryOfOrigin,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],

          if (_matchedDbItem != null) ...[
            const SizedBox(height: 12),
            _buildMatchedDatabaseBanner(),
          ],

          const SizedBox(height: 18),
          const Divider(color: Color(0xFF334155), height: 1),
          const SizedBox(height: 18),

          // Nama Produk
          _buildTextField(
            label: 'Nama Produk Retail',
            hint: 'Contoh: Indomie Mi Goreng Spesial 85g',
            controller: _nameCtrl,
            icon: Icons.inventory_2_outlined,
            isRequired: true,
          ),
          const SizedBox(height: 14),

          // Baris Brand & Kategori
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'Merek / Brand',
                  hint: 'Contoh: Indofood, Mayora, Unilever',
                  controller: _brandCtrl,
                  icon: Icons.branding_watermark_outlined,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildCategoryDropdown(),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Baris Harga Jual & Harga Beli (HPP)
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'Harga Jual (Rp)',
                  hint: '3500',
                  controller: _priceCtrl,
                  icon: Icons.sell_outlined,
                  isNumeric: true,
                  isRequired: true,
                  prefixText: 'Rp ',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildTextField(
                  label: 'Harga Beli / HPP (Rp)',
                  hint: '2900',
                  controller: _costCtrl,
                  icon: Icons.price_change_outlined,
                  isNumeric: true,
                  prefixText: 'Rp ',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Baris Stok & Satuan & SKU
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'Stok Awal',
                  hint: '24',
                  controller: _stockCtrl,
                  icon: Icons.warehouse_outlined,
                  isNumeric: true,
                  isRequired: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildUnitDropdown(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildTextField(
                  label: 'Kode SKU',
                  hint: 'Otomatis',
                  controller: _skuCtrl,
                  icon: Icons.tag_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarcodeFieldWithScanButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nomor Barcode (EAN-13 / UPC / GS1)',
          style: TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _barcodeCtrl,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
                keyboardType: TextInputType.number,
                onChanged: _lookupBarcode,
                decoration: InputDecoration(
                  hintText: '899xxxxxxxxxx',
                  hintStyle: const TextStyle(color: Color(0xFF64748B)),
                  prefixIcon: const Icon(Icons.barcode_reader,
                      color: Color(0xFF38BDF8), size: 20),
                  suffixIcon: _barcodeCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded,
                              color: Color(0xFF94A3B8), size: 18),
                          onPressed: () {
                            _barcodeCtrl.clear();
                            _lookupBarcode('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF1E293B),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF475569)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFF38BDF8), width: 1.6),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () => setState(() => _isScanningCamera = true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.camera_alt_rounded, size: 18),
              label: const Text(
                'Scan Kamera',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMatchedDatabaseBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B).withAlpha(150),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF10B981).withAlpha(100)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withAlpha(40),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.verified_rounded,
                color: Color(0xFF34D399), size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Terdeteksi dari Database Produk Retail Indonesia',
                  style: TextStyle(
                    color: Color(0xFF6EE7B7),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'Data merek ${_matchedDbItem!.brand} & estimasi harga ${formatRupiah(_matchedDbItem!.defaultPrice)} telah diisikan otomatis.',
                  style: const TextStyle(
                    color: Color(0xFFA7F3D0),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    bool isRequired = false,
    bool isNumeric = false,
    String? prefixText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (isRequired)
              const Text(' *',
                  style: TextStyle(color: Color(0xFFF87171), fontSize: 13)),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          style: const TextStyle(color: Colors.white, fontSize: 13.5),
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          validator: isRequired
              ? (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null
              : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5),
            prefixText: prefixText,
            prefixStyle: const TextStyle(
                color: Color(0xFF38BDF8), fontWeight: FontWeight.w700),
            prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 18),
            filled: true,
            fillColor: const Color(0xFF1E293B),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF334155)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF38BDF8), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kategori',
          style: TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              dropdownColor: const Color(0xFF1E293B),
              icon: const Icon(Icons.arrow_drop_down_rounded,
                  color: Color(0xFF94A3B8)),
              items: _categories.map((c) {
                return DropdownMenuItem<String>(
                  value: c,
                  child: Text(
                    c,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategory = val);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnitDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Satuan',
          style: TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedUnit,
              isExpanded: true,
              dropdownColor: const Color(0xFF1E293B),
              icon: const Icon(Icons.arrow_drop_down_rounded,
                  color: Color(0xFF94A3B8)),
              items: _units.map((u) {
                return DropdownMenuItem<String>(
                  value: u,
                  child: Text(
                    u,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedUnit = val);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(19)),
        border: Border(top: BorderSide(color: Color(0xFF334155))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFCBD5E1),
              side: const BorderSide(color: Color(0xFF475569)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Batal'),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: _saveProduct,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.check_circle_rounded, size: 18),
            label: const Text(
              'Simpan Produk ke Katalog',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}
