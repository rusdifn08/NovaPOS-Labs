import 'package:flutter/material.dart';
import '../../../core/database/local_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../../shared/atoms/supernova_icons.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../dashboard/presentation/app_shell.dart';
import '../../pos/data/repositories/local_product_repository.dart';
import '../../pos/domain/entities/product.dart';
import '../data/repositories/local_stock_ledger_repository.dart';
import '../domain/services/inventory_service.dart';
import '../../barcode/presentation/dialogs/add_product_with_barcode_dialog.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final db = InMemoryLocalDatabase();
  final repo = const LocalProductRepository();
  late final LocalStockLedgerRepository ledger;
  late final InventoryService service;

  List<Product> products = [];
  String location = 'storefront'; // 'storefront' or 'main'
  bool loading = true;
  String searchQuery = '';
  String selectedCategory = 'Semua';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    ledger = LocalStockLedgerRepository(db);
    service = InventoryService(ledger);
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) setState(() => loading = true);
    await db.initialize();
    products = await repo.getProducts();
    for (final p in products) {
      await service.seedOpeningBalance(
        productId: p.id,
        quantity: p.stock,
        locationId: location,
      );
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _openAddProductWithBarcode() async {
    final newProduct = await AddProductWithBarcodeDialog.show(context: context);
    if (newProduct != null) {
      await repo.addProduct(newProduct);
      await service.seedOpeningBalance(
        productId: newProduct.id,
        quantity: newProduct.stock,
        locationId: location,
      );
      await _load();
      if (mounted) {
        showProToast(
          context,
          'Produk ${newProduct.name} berhasil ditambahkan ke katalog & inventori!',
          icon: Icons.check_circle_rounded,
          color: AppColors.success,
        );
      }
    }
  }

  Future<void> _showAdjustmentModal(Product p, int currentStock) async {
    int delta = 0;
    String reason = 'Koreksi Stok Opname Fisik';
    final reasons = [
      'Barang Masuk / Pembelian Baru',
      'Koreksi Stok Opname Fisik',
      'Barang Rusak / Kadaluarsa (Expired)',
      'Sample / Konsumsi Toko',
    ];

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final newStock = currentStock + delta;
          return ProDialog(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.brand.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const SupernovaIcon(
                    type: SupernovaIconType.warehouse,
                    size: 22,
                    color: AppColors.brand,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Adjustment Stok · ${p.name}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Lokasi: ${location == 'storefront' ? 'Etalase Toko' : 'Gudang Utama'} · SKU: ${p.sku}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stock preview banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.paleBlue.withAlpha(100),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Stok Saat Ini', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                            Text('$currentStock ${p.unit}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const Icon(Icons.arrow_forward_rounded, color: AppColors.muted, size: 20),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Stok Baru', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                            Text(
                              '$newStock ${p.unit}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: newStock < 0
                                    ? AppColors.danger
                                    : (delta > 0 ? AppColors.success : (delta < 0 ? AppColors.warning : AppColors.ink)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stepper Adjuster
                  const Text('Ubah Jumlah (+ / -)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StepButton(
                        label: '-10',
                        color: AppColors.danger,
                        onTap: () => setModalState(() => delta -= 10),
                      ),
                      const SizedBox(width: 6),
                      _StepButton(
                        label: '-1',
                        color: AppColors.danger,
                        onTap: () => setModalState(() => delta -= 1),
                      ),
                      Container(
                        width: 90,
                        height: 44,
                        alignment: Alignment.center,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.brand, width: 1.5),
                        ),
                        child: Text(
                          delta > 0 ? '+$delta' : '$delta',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: delta > 0 ? AppColors.success : (delta < 0 ? AppColors.danger : AppColors.ink),
                          ),
                        ),
                      ),
                      _StepButton(
                        label: '+1',
                        color: AppColors.success,
                        onTap: () => setModalState(() => delta += 1),
                      ),
                      const SizedBox(width: 6),
                      _StepButton(
                        label: '+10',
                        color: AppColors.success,
                        onTap: () => setModalState(() => delta += 10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Reason Dropdown
                  const Text('Alasan Penyesuaian', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: reason,
                    isExpanded: true,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    items: reasons.map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12.5)))).toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => reason = v);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: delta == 0 || newStock < 0
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: const Text('Simpan Penyesuaian'),
              ),
            ],
          );
        },
      ),
    );

    if (result == true && delta != 0) {
      try {
        await service.adjustStock(
          productId: p.id,
          delta: delta,
          reason: reason,
          locationId: location,
        );
        await _load();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Berhasil menyesuaikan stok ${p.name} ($delta)'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
  }

  Future<void> _showTransferModal(Product p, int currentStock) async {
    int transferQty = 1;
    final toLocation = location == 'main' ? 'storefront' : 'main';
    final fromName = location == 'storefront' ? 'Etalase Toko' : 'Gudang Utama';
    final toName = toLocation == 'storefront' ? 'Etalase Toko' : 'Gudang Utama';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return ProDialog(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.violet.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.swap_horiz_rounded, color: AppColors.violet, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Transfer Antar Lokasi · ${p.name}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'SKU: ${p.sku} · Stok tersedia: $currentStock ${p.unit}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Transfer Diagram
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.violet.withAlpha(20), AppColors.brand.withAlpha(20)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.violet.withAlpha(40)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Text('DARI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.muted)),
                            const SizedBox(height: 2),
                            Text(fromName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.violet)),
                          ],
                        ),
                        const Icon(Icons.double_arrow_rounded, color: AppColors.violet, size: 24),
                        Column(
                          children: [
                            const Text('MENUJU', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.muted)),
                            const SizedBox(height: 2),
                            Text(toName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.brand)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  const Text('Jumlah Unit yang Dipindahkan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StepButton(
                        label: '-5',
                        color: AppColors.muted,
                        onTap: () => setModalState(() => transferQty = (transferQty - 5).clamp(1, currentStock)),
                      ),
                      const SizedBox(width: 6),
                      _StepButton(
                        label: '-1',
                        color: AppColors.muted,
                        onTap: () => setModalState(() => transferQty = (transferQty - 1).clamp(1, currentStock)),
                      ),
                      Container(
                        width: 80,
                        height: 44,
                        alignment: Alignment.center,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.violet, width: 1.5),
                        ),
                        child: Text(
                          '$transferQty',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.violet),
                        ),
                      ),
                      _StepButton(
                        label: '+1',
                        color: AppColors.violet,
                        onTap: () => setModalState(() => transferQty = (transferQty + 1).clamp(1, currentStock)),
                      ),
                      const SizedBox(width: 6),
                      _StepButton(
                        label: '+5',
                        color: AppColors.violet,
                        onTap: () => setModalState(() => transferQty = (transferQty + 5).clamp(1, currentStock)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      onPressed: currentStock > 0 ? () => setModalState(() => transferQty = currentStock) : null,
                      icon: const Icon(Icons.all_inclusive_rounded, size: 16),
                      label: Text('Transfer Maksimum ($currentStock unit)'),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: currentStock <= 0 || transferQty <= 0
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: const Text('Konfirmasi Pindah Stok'),
              ),
            ],
          );
        },
      ),
    );

    if (result == true && transferQty > 0) {
      try {
        await service.transfer(
          productId: p.id,
          quantity: transferQty,
          transferId: 'MOVE-${DateTime.now().microsecondsSinceEpoch}',
          fromLocationId: location,
          toLocationId: toLocation,
        );
        await _load();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Berhasil memindahkan $transferQty ${p.unit} ke $toName'),
              backgroundColor: AppColors.brand,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 680;

    // Filter products by search and category
    final filteredProducts = products.where((p) {
      final matchesSearch = searchQuery.isEmpty ||
          p.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          p.sku.toLowerCase().contains(searchQuery.toLowerCase()) ||
          p.barcode.toLowerCase().contains(searchQuery.toLowerCase()) ||
          p.brand.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesCategory = selectedCategory == 'Semua' ||
          (selectedCategory == 'Stok Kritis' ? p.stock <= 10 : p.category.toLowerCase().contains(selectedCategory.toLowerCase()));

      return matchesSearch && matchesCategory;
    }).toList();

    // Summary calculation
    final totalInventoryValue = products.fold<int>(0, (sum, p) => sum + (p.price * p.stock));
    final lowStockCount = products.where((p) => p.stock <= 10).length;

    return PageFrame(
      title: 'Inventori & Pergudangan',
      subtitle: 'Pantau saldo stok, HPP harga jual, dan mutasi offline real-time.',
      icon: Icons.inventory_2_rounded,
      accent: AppColors.warning,
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Top Header Stats
                Padding(
                  padding: EdgeInsets.fromLTRB(isCompact ? 16 : 24, 4, isCompact ? 16 : 24, 12),
                  child: Column(
                    children: [
                      LayoutBuilder(builder: (context, box) {
                        final statCards = [
                          _InventoryStatCard(
                            title: 'Total Nilai Aset Stok',
                            value: formatRupiah(totalInventoryValue),
                            subtitle: '${products.length} SKU katalog aktif',
                            customIcon: SupernovaIconType.warehouse,
                            color: AppColors.brand,
                          ),
                          _InventoryStatCard(
                            title: 'Total Fisik Barang',
                            value: '${products.fold<int>(0, (sum, p) => sum + p.stock)} unit',
                            subtitle: 'Tercatat di ${location == 'storefront' ? 'Etalase' : 'Gudang'}',
                            customIcon: SupernovaIconType.productsSold,
                            color: AppColors.violet,
                          ),
                          _InventoryStatCard(
                            title: 'Stok Menipis / Kritis',
                            value: '$lowStockCount SKU',
                            subtitle: lowStockCount > 0 ? 'Perlu tindakan restock' : 'Semua aman',
                            customIcon: SupernovaIconType.lowStock,
                            color: lowStockCount > 0 ? AppColors.danger : AppColors.success,
                          ),
                        ];

                        if (box.maxWidth < 750) {
                          return Column(
                            children: [
                              statCards[0],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(child: statCards[1]),
                                  const SizedBox(width: 8),
                                  Expanded(child: statCards[2]),
                                ],
                              ),
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: statCards[0]),
                            const SizedBox(width: 12),
                            Expanded(child: statCards[1]),
                            const SizedBox(width: 12),
                            Expanded(child: statCards[2]),
                          ],
                        );
                      }),
                      const SizedBox(height: 14),

                      // Location Toggle & Search Bar
                      Row(
                        children: [
                          // Location Segmented Buttons
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: AppColors.paleBlue.withAlpha(120),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Row(
                              children: [
                                _LocationTabPill(
                                  label: '🏪 Etalase Depan',
                                  active: location == 'storefront',
                                  onTap: () {
                                    if (location != 'storefront') {
                                      setState(() => location = 'storefront');
                                      _load();
                                    }
                                  },
                                ),
                                _LocationTabPill(
                                  label: '🏭 Gudang Utama',
                                  active: location == 'main',
                                  onTap: () {
                                    if (location != 'main') {
                                      setState(() => location = 'main');
                                      _load();
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Search Box
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (v) => setState(() => searchQuery = v),
                              decoration: InputDecoration(
                                hintText: 'Cari produk, SKU, barcode...',
                                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                                suffixIcon: searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear_rounded, size: 18),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => searchQuery = '');
                                        },
                                      )
                                    : null,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.line),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Tombol Tambah Produk via Barcode Retail
                          ElevatedButton.icon(
                            onPressed: _openAddProductWithBarcode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F766E),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                            label: const Text(
                              'Scan & Tambah Barcode',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Refresh Button
                          IconButton.filledTonal(
                            onPressed: _load,
                            tooltip: 'Sinkronisasi Ulang Saldo',
                            icon: const Icon(Icons.refresh_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Category Filter Pills
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _CategoryFilterChip(
                              label: 'Semua Produk (${products.length})',
                              active: selectedCategory == 'Semua',
                              onTap: () => setState(() => selectedCategory = 'Semua'),
                            ),
                            const SizedBox(width: 6),
                            _CategoryFilterChip(
                              label: '🍜 Makanan & Mie',
                              active: selectedCategory == 'Makanan',
                              onTap: () => setState(() => selectedCategory = 'Makanan'),
                            ),
                            const SizedBox(width: 6),
                            _CategoryFilterChip(
                              label: '🥤 Minuman Dingin',
                              active: selectedCategory == 'Minuman',
                              onTap: () => setState(() => selectedCategory = 'Minuman'),
                            ),
                            const SizedBox(width: 6),
                            _CategoryFilterChip(
                              label: '🍿 Snack & Camilan',
                              active: selectedCategory == 'Snack',
                              onTap: () => setState(() => selectedCategory = 'Snack'),
                            ),
                            const SizedBox(width: 6),
                            _CategoryFilterChip(
                              label: '🍚 Sembako & Dapur',
                              active: selectedCategory == 'Sembako',
                              onTap: () => setState(() => selectedCategory = 'Sembako'),
                            ),
                            const SizedBox(width: 6),
                            _CategoryFilterChip(
                              label: '⚠️ Stok Menipis ($lowStockCount)',
                              active: selectedCategory == 'Stok Kritis',
                              isAlert: true,
                              onTap: () => setState(() => selectedCategory = 'Stok Kritis'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Product Cards List
                Expanded(
                  child: filteredProducts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 54, color: AppColors.muted.withAlpha(120)),
                              const SizedBox(height: 12),
                              const Text('Tidak ada produk yang cocok dengan pencarian', style: TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text('Coba reset kata kunci pencarian Anda.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(isCompact ? 16 : 24, 0, isCompact ? 16 : 24, 24),
                          itemCount: filteredProducts.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (_, i) => _ProProductCard(
                            product: filteredProducts[i],
                            ledger: ledger,
                            location: location,
                            onAdjust: (curStock) => _showAdjustmentModal(filteredProducts[i], curStock),
                            onTransfer: (curStock) => _showTransferModal(filteredProducts[i], curStock),
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

class _InventoryStatCard extends StatelessWidget {
  const _InventoryStatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.customIcon,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final SupernovaIconType customIcon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withAlpha(190)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SupernovaIcon(type: customIcon, size: 22, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.3)),
                Text(subtitle, style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationTabPill extends StatelessWidget {
  const _LocationTabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.navy.withAlpha(20),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? AppColors.brand : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.isAlert = false,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    final activeColor = isAlert ? AppColors.danger : AppColors.brand;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? activeColor : (isAlert ? AppColors.danger.withAlpha(90) : AppColors.line),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? Colors.white : (isAlert ? AppColors.danger : AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class _ProProductCard extends StatelessWidget {
  const _ProProductCard({
    required this.product,
    required this.ledger,
    required this.location,
    required this.onAdjust,
    required this.onTransfer,
  });

  final Product product;
  final LocalStockLedgerRepository ledger;
  final String location;
  final ValueChanged<int> onAdjust;
  final ValueChanged<int> onTransfer;

  @override
  Widget build(BuildContext context) {
    // Estimasi HPP (Modal) ~ 78% dari harga jual
    final hpp = (product.price * 0.78).round();
    final grossProfit = product.price - hpp;
    final marginPercent = ((grossProfit / product.price) * 100).toStringAsFixed(0);

    return FutureBuilder<int>(
      future: ledger.getBalance(product.id, locationId: location),
      builder: (context, snapshot) {
        final stock = snapshot.data ?? product.stock;
        final isCritical = stock <= 5;
        final isLow = stock > 5 && stock <= 15;
        final stockColor = isCritical ? AppColors.danger : (isLow ? AppColors.warning : AppColors.success);

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCritical ? AppColors.danger.withAlpha(60) : AppColors.line,
              width: isCritical ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withAlpha(isCritical ? 12 : 6),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 620;

              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Category Icon Container
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.paleBlue,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Center(
                          child: Icon(
                            product.category.contains('Minuman')
                                ? Icons.local_drink_rounded
                                : (product.category.contains('Snack') ? Icons.cookie_outlined : Icons.inventory_2_rounded),
                            color: AppColors.brand,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Product Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.brand.withAlpha(20),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    product.category,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brand,
                                    ),
                                  ),
                                ),
                                if (product.brand.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    '· ${product.brand}',
                                    style: const TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'SKU: ${product.sku} · Barcode: ${product.barcode}',
                              style: const TextStyle(fontSize: 11, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),

                      // Right Stock Status Tag
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: stockColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: stockColor.withAlpha(60)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$stock ${product.unit}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: stockColor,
                              ),
                            ),
                            Text(
                              isCritical ? 'Kritis!' : (isLow ? 'Menipis' : 'Stok Aman'),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: stockColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 10),

                  // Bottom Pricing Grid & Action Buttons
                  Row(
                    children: [
                      // Pricing Layout
                      Expanded(
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Harga Jual', style: TextStyle(fontSize: 10, color: AppColors.muted)),
                                Text(
                                  formatRupiah(product.price),
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.brand),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Estimasi HPP', style: TextStyle(fontSize: 10, color: AppColors.muted)),
                                Text(
                                  formatRupiah(hpp),
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.success.withAlpha(20),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '+$marginPercent% Margin',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.success),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Action Buttons
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => onAdjust(stock),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: isNarrow ? 10 : 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                            ),
                            icon: const Icon(Icons.tune_rounded, size: 16),
                            label: Text(isNarrow ? 'Koreksi' : 'Koreksi Stok', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.tonalIcon(
                            onPressed: () => onTransfer(stock),
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: isNarrow ? 10 : 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                            ),
                            icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                            label: Text(isNarrow ? 'Pindah' : 'Pindah Lokasi', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: color),
        ),
      ),
    );
  }
}
