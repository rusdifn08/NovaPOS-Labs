import 'package:flutter/material.dart';

import '../../../core/database/local_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/atoms/buttons/primary_gradient_button.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../dashboard/presentation/app_shell.dart';
import '../../inventory/data/repositories/local_stock_ledger_repository.dart';
import '../../inventory/domain/services/inventory_service.dart';
import '../data/repositories/local_product_repository.dart';
import '../data/repositories/local_transaction_repository.dart';
import '../domain/entities/product.dart';
import '../domain/services/cart_calculator.dart';
import '../domain/services/checkout_service.dart';
import '../domain/services/payment_calculator.dart';
import 'camera_ai_scanner_dialog.dart';
import 'payment_dialog.dart';
import '../../barcode/presentation/dialogs/cashier_barcode_scanner_dialog.dart';
import '../../barcode/presentation/dialogs/add_product_with_barcode_dialog.dart';

class PosPage extends StatefulWidget {
  const PosPage({super.key});
  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  final repo = const LocalProductRepository();
  final calc = const CartCalculator(taxRate: .11);
  final query = TextEditingController();
  final database = InMemoryLocalDatabase();
  late final CheckoutService checkoutService;
  late final InventoryService inventoryService;
  bool databaseReady = false;
  List<Product> products = const [];
  final cart = <String, CartLine>{};
  String category = 'Semua';

  static const List<({String id, String label, IconData icon})> _categoryList = [
    (id: 'Semua', label: 'Semua', icon: Icons.grid_view_rounded),
    (id: 'Makanan & Mie', label: 'Makanan & Mie', icon: Icons.ramen_dining_rounded),
    (id: 'Minuman', label: 'Minuman', icon: Icons.local_cafe_rounded),
    (id: 'Snack', label: 'Snack & Biskuit', icon: Icons.cookie_rounded),
    (id: 'Rokok', label: 'Rokok', icon: Icons.smoking_rooms_rounded),
    (id: 'Sembako', label: 'Sembako', icon: Icons.shopping_basket_rounded),
    (id: 'Paket', label: 'Paket', icon: Icons.inventory_2_rounded),
  ];

  @override
  void initState() {
    super.initState();
    inventoryService = InventoryService(LocalStockLedgerRepository(database));
    checkoutService = CheckoutService(
      LocalTransactionRepository(database),
      inventoryService: inventoryService,
    );
    _initializeDatabase();
  }

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  Future<void> _initializeDatabase() async {
    await database.initialize();
    await _load();
    if (mounted) setState(() => databaseReady = true);
  }

  Future<void> _load() async {
    final value = await repo.getProducts();
    for (final product in value) {
      await inventoryService.seedOpeningBalance(
        productId: product.id,
        quantity: product.stock,
      );
    }
    if (mounted) setState(() => products = value);
  }

  List<Product> get filtered {
    final q = query.text.trim().toLowerCase();
    return products.where((p) {
      final matchesCategory = category == 'Semua' || p.category == category;
      final matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.barcode.contains(q) ||
          p.sku.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void add(Product p) {
    final old = cart[p.id];
    if (old != null && old.quantity >= p.stock) {
      showProToast(
        context,
        'Stok ${p.name} hanya tersedia ${p.stock} unit',
        icon: Icons.warning_amber_rounded,
        color: AppColors.warning,
      );
      return;
    }
    setState(() =>
        cart[p.id] = CartLine(product: p, quantity: (old?.quantity ?? 0) + 1));
  }

  void change(CartLine line, int amount) {
    final quantity = line.quantity + amount;
    if (quantity > line.product.stock) {
      showProToast(
        context,
        'Stok ${line.product.name} maksimal ${line.product.stock}',
        icon: Icons.warning_amber_rounded,
        color: AppColors.warning,
      );
      return;
    }
    setState(() {
      if (quantity <= 0) {
        cart.remove(line.product.id);
      } else {
        cart[line.product.id] = line.copyWith(quantity: quantity);
      }
    });
  }

  Future<void> _onProductCreated(Product newProduct) async {
    await repo.addProduct(newProduct);
    await inventoryService.seedOpeningBalance(
      productId: newProduct.id,
      quantity: newProduct.stock,
    );
    await _load();
  }

  void _openBarcodeScanner() {
    CashierBarcodeScannerDialog.show(
      context: context,
      catalog: products,
      onAddToCart: add,
      onProductAddedToCatalog: _onProductCreated,
    );
  }

  Future<void> _openAddProductWithBarcode() async {
    final newProduct = await AddProductWithBarcodeDialog.show(context: context);
    if (newProduct != null) {
      await _onProductCreated(newProduct);
      if (mounted) {
        showProToast(
          context,
          'Produk ${newProduct.name} berhasil ditambahkan ke katalog',
          icon: Icons.check_circle_rounded,
          color: AppColors.success,
        );
      }
    }
  }

  void _openScanner(ScannerMode mode) {
    if (mode == ScannerMode.catalogAdd) {
      _openAddProductWithBarcode();
      return;
    }
    CameraAiScannerDialog.show(
      context: context,
      catalog: products,
      onAddToCart: add,
      onProductAddedToCatalog: _onProductCreated,
      mode: mode,
    );
  }

  Future<void> _checkout(CartTotals totals) async {
    if (!databaseReady) return;
    final payment = await showDialog<PaymentResult>(
      context: context,
      builder: (_) => PaymentDialog(total: totals.total),
    );
    if (payment == null || !mounted) return;
    await checkoutService.complete(
      cashierId: 'cashier-1',
      lines: cart.values.toList(),
      totals: totals,
      paymentMethod: payment.method,
    );
    if (!mounted) return;
    setState(cart.clear);
    showProToast(
      context,
      'Transaksi berhasil · Kembalian ${formatRupiah(payment.change)}',
      icon: Icons.receipt_long_rounded,
      color: AppColors.success,
    );
  }

  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'Kasir & POS',
        subtitle: 'Point of Sale Retail & Supermarket Indonesia',
        icon: Icons.point_of_sale_rounded,
        accent: AppColors.brand,
        child: LayoutBuilder(builder: (context, size) {
          final totals = calc.calculate(cart.values);
          final isCompact = size.maxWidth < 850;
          final isPhone = size.maxWidth < 600;

          final catalog = Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  isCompact ? 16 : 24, 0, isCompact ? 16 : 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search bar + Barcode Scanner + AI Action Buttons
                  Row(children: [
                    Expanded(
                      child: ProSearchField(
                        controller: query,
                        hint: 'Cari produk, merek (Indomie, Sampoerna...), atau scan barcode',
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Tombol Scan Barcode Kasir EAN-13 (GS1 Retail)
                    _AiScannerActionButton(
                      onTap: _openBarcodeScanner,
                      label: isPhone ? '' : (isCompact ? 'Barcode' : 'Scan Barcode'),
                      icon: Icons.qr_code_scanner_rounded,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Tombol AI Visual Camera Scanner
                    _AiScannerActionButton(
                      onTap: () => _openScanner(ScannerMode.cashierScan),
                      label: isCompact ? 'Scan AI' : 'Scan Produk AI',
                      icon: Icons.center_focus_strong_rounded,
                      gradient: AppGradients.ai,
                    ),
                    const SizedBox(width: 6),
                    // Tombol Tambah Produk via Barcode Retail
                    _AiScannerActionButton(
                      onTap: _openAddProductWithBarcode,
                      label: isCompact ? '+' : 'Daftar Baru',
                      icon: Icons.add_business_rounded,
                      gradient: AppGradients.of(AppColors.violet),
                    ),
                  ]),
                  const SizedBox(height: 14),

                  // Kategori Pilihan Profesional & Kontras Tinggi (Tidak Putih di atas Putih)
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categoryList.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = _categoryList[index];
                        final isSelected = category == item.id;
                        final count = item.id == 'Semua'
                            ? products.length
                            : products.where((p) => p.category == item.id).length;

                        return _ProfessionalCategoryChip(
                          label: item.label,
                          icon: item.icon,
                          count: count,
                          isSelected: isSelected,
                          onTap: () => setState(() => category = item.id),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Grid Katalog Produk
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.search_off_rounded,
                                    size: 48, color: AppColors.muted),
                                const SizedBox(height: 10),
                                Text(
                                  'Tidak ada produk ditemukan untuk "$category"',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Gunakan tombol Scan AI di atas untuk mengenali barang baru',
                                  style: TextStyle(
                                      color: AppColors.muted, fontSize: 12),
                                ),
                              ],
                            ),
                          )
                        : GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: isCompact ? 180 : 210,
                              crossAxisSpacing: isCompact ? 10 : 14,
                              mainAxisSpacing: isCompact ? 10 : 14,
                              childAspectRatio: isCompact ? 0.88 : 0.92,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) => ProductCard(
                              product: filtered[index],
                              inCartQty: cart[filtered[index].id]?.quantity ?? 0,
                              onTap: () => add(filtered[index]),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );

          final order = OrderPanel(
            lines: cart.values.toList(),
            totals: totals,
            onChange: change,
            onCheckout: () => _checkout(totals),
            checkoutEnabled: databaseReady,
          );

          if (!isCompact) {
            return Row(
              children: [
                catalog,
                SizedBox(
                  width: 360,
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(left: BorderSide(color: AppColors.line)),
                    ),
                    child: order,
                  ),
                ),
              ],
            );
          }

          return Column(children: [
            catalog,
            CartSummaryBar(
              itemCount:
                  cart.values.fold(0, (sum, line) => sum + line.quantity),
              total: totals.total,
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => DraggableScrollableSheet(
                  initialChildSize: 0.75,
                  minChildSize: 0.45,
                  maxChildSize: 0.94,
                  builder: (context, scrollController) => Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(26)),
                    ),
                    child: Column(children: [
                      const SizedBox(height: 12),
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.line,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Expanded(
                        child: OrderPanel(
                          lines: cart.values.toList(),
                          totals: totals,
                          onChange: change,
                          onCheckout: () {
                            Navigator.of(context).pop();
                            _checkout(totals);
                          },
                          checkoutEnabled: databaseReady,
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ]);
        }),
      );
}

/// Tombol Aksi AI Scanner dengan Glow & Gradasi
class _AiScannerActionButton extends StatelessWidget {
  const _AiScannerActionButton({
    required this.onTap,
    required this.label,
    required this.icon,
    required this.gradient,
  });

  final VoidCallback onTap;
  final String label;
  final IconData icon;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) => PressableScale(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: EdgeInsets.symmetric(
              horizontal: (label.isEmpty || label == '+') ? 11 : 12),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.brand.withAlpha(50),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              if (label.isNotEmpty && label != '+') ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

/// Chip Kategori Profesional & Kontras Tinggi (Menjamin tidak ada teks putih di atas putih)
class _ProfessionalCategoryChip extends StatelessWidget {
  const _ProfessionalCategoryChip({
    required this.label,
    required this.icon,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressableScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            // KONTRAST TINGGI:
            // Aktif: Gradasi Biru Brand dengan Teks Putih Bersih
            // Tidak Aktif: Background Putih dengan Border Halus & Teks Hitam Pekat (AppColors.ink)
            gradient: isSelected ? AppGradients.brand : null,
            color: isSelected ? null : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isSelected ? Colors.transparent : const Color(0xFFCBD5E1),
              width: isSelected ? 0 : 1.3,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.brand.withAlpha(80),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: AppColors.navy.withAlpha(8),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : AppColors.brand,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                  // Teks aktif: PUTIH, Teks tidak aktif: HITAM PEKAT (INk)
                  color: isSelected ? Colors.white : AppColors.ink,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withAlpha(55)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

/// Kartu Produk Profesional dengan Badge Merek & Stok Indonesia
class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.onTap,
    this.inCartQty = 0,
    super.key,
  });

  final Product product;
  final VoidCallback onTap;
  final int inCartQty;

  @override
  Widget build(BuildContext context) {
    final lowStock = product.stock <= 15;
    final emoji = _categoryEmoji(product.category);

    return HoverCard(
      onTap: onTap,
      accent: AppColors.brand,
      padding: const EdgeInsets.all(12),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Visual Container with Category Emoji & In-Cart Badge
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFFEEF5FF),
                        AppColors.paleBlue.withAlpha(160),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 38),
                    ),
                  ),
                ),
                // In-Cart Qty Badge
                if (inCartQty > 0)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: AppGradients.brand,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brand.withAlpha(80),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        'x$inCartQty',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                // Category Pill
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(220),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      product.brand.isNotEmpty ? product.brand : product.category,
                      maxLines: 1,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Product Name
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              color: AppColors.ink,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),

          // Price & Stock
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatRupiah(product.price),
                      style: const TextStyle(
                        color: AppColors.brand,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Sisa ${product.stock} ${product.unit}',
                      style: TextStyle(
                        color: lowStock ? AppColors.warning : AppColors.muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.brand.withAlpha(20),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.add_rounded,
                    color: AppColors.brand, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _categoryEmoji(String cat) {
    if (cat.contains('Mie') || cat.contains('Makanan')) return '🍜';
    if (cat.contains('Minuman')) return '🥤';
    if (cat.contains('Snack')) return '🥔';
    if (cat.contains('Rokok')) return '🚬';
    if (cat.contains('Sembako')) return '🌾';
    if (cat.contains('Paket')) return '📦';
    return '🛍️';
  }
}

class CartSummaryBar extends StatelessWidget {
  const CartSummaryBar(
      {required this.itemCount,
      required this.total,
      required this.onTap,
      super.key});
  final int itemCount;
  final int total;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: AppGradients.brand,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brand.withAlpha(80),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.shopping_bag_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          itemCount == 0
                              ? 'Keranjang kosong'
                              : '$itemCount item belanja',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 11.5),
                        ),
                        Text(formatRupiah(total),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800)),
                      ]),
                ),
                const Icon(Icons.keyboard_arrow_up_rounded,
                    color: Colors.white, size: 22),
              ]),
            ),
          ),
        ),
      );
}

class OrderPanel extends StatelessWidget {
  const OrderPanel(
      {required this.lines,
      required this.totals,
      required this.onChange,
      required this.onCheckout,
      required this.checkoutEnabled,
      super.key});
  final List<CartLine> lines;
  final CartTotals totals;
  final void Function(CartLine, int) onChange;
  final VoidCallback onCheckout;
  final bool checkoutEnabled;
  @override
  Widget build(BuildContext context) => Container(
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.receipt_long_rounded,
              color: AppColors.brand, size: 20),
          const SizedBox(width: 8),
          const Text('Pesanan saat ini',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const Spacer(),
          if (lines.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.brand.withAlpha(20),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${lines.fold(0, (s, l) => s + l.quantity)} item',
                style: const TextStyle(
                  color: AppColors.brand,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        Expanded(
            child: lines.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shopping_basket_outlined,
                            size: 44, color: AppColors.muted),
                        SizedBox(height: 8),
                        Text('Belum ada pesanan',
                            style: TextStyle(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600)),
                        SizedBox(height: 4),
                        Text('Klik produk atau scan dengan AI Kamera',
                            style: TextStyle(
                                color: AppColors.subtle, fontSize: 11.5)),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: lines.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final line = lines[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          line.product.name,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${formatRupiah(line.product.price)} × ${line.quantity} = ${formatRupiah(line.subtotal)}',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => onChange(line, -1),
                              icon: const Icon(Icons.remove_circle_outline,
                                  size: 19, color: AppColors.muted),
                            ),
                            Text(
                              '${line.quantity}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 13.5),
                            ),
                            IconButton(
                              onPressed: () => onChange(line, 1),
                              icon: const Icon(Icons.add_circle_outline,
                                  size: 19, color: AppColors.brand),
                            ),
                          ],
                        ),
                      );
                    },
                  )),
        const Divider(),
        _TotalLine(label: 'Subtotal', value: totals.subtotal),
        _TotalLine(label: 'PPN 11%', value: totals.tax),
        _TotalLine(label: 'Total Belanja', value: totals.total, strong: true),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: PrimaryGradientButton(
            label: 'Lanjut Pembayaran (${formatRupiah(totals.total)})',
            icon: Icons.payments_rounded,
            onPressed: lines.isEmpty || !checkoutEnabled ? null : onCheckout,
          ),
        ),
      ]));
}

class _TotalLine extends StatelessWidget {
  const _TotalLine(
      {required this.label, required this.value, this.strong = false});
  final String label;
  final int value;
  final bool strong;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: TextStyle(
                color: strong ? AppColors.ink : AppColors.muted,
                fontWeight: strong ? FontWeight.w800 : FontWeight.w500)),
        Text(formatRupiah(value),
            style: TextStyle(
                fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                fontSize: strong ? 18 : 13))
      ]));
}
