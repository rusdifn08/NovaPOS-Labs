import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../dashboard/presentation/app_shell.dart' show PageFrame;
import '../domain/entities/purchase_order.dart';

/// PRD Modul 2 — Purchase Order & Goods Receipt (GRN).
class PurchasingPage extends StatelessWidget {
  const PurchasingPage({super.key});

  static final _suppliers = <Supplier>[
    const Supplier(id: 's1', name: 'PT Kopi Nusantara', phone: '021-555-123'),
    const Supplier(id: 's2', name: 'CV Sumber Pangan', phone: '021-555-456'),
    const Supplier(id: 's3', name: 'UD Kemasan Jaya', phone: '021-555-789'),
  ];

  static final _orders = <PurchaseOrder>[
    PurchaseOrder(
      id: 'PO-001',
      supplierId: 's1',
      status: PoStatus.ordered,
      items: const [
        PoItem(
            productId: 'b1',
            productName: 'Arabica Beans 1kg',
            quantity: 10,
            unitCost: 185000),
        PoItem(
            productId: 'b2',
            productName: 'Robusta Beans 1kg',
            quantity: 5,
            unitCost: 120000),
      ],
    ),
    PurchaseOrder(
      id: 'PO-002',
      supplierId: 's3',
      status: PoStatus.received,
      items: const [
        PoItem(
            productId: 'p1',
            productName: 'Paper Cup 12oz',
            quantity: 500,
            unitCost: 350,
            receivedQty: 500),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'Pembelian',
        subtitle: 'Purchase order ke supplier & goods receipt',
        child: ListView(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Buat PO'),
              ),
            ),
            const SizedBox(height: 16),
            const SectionHeader(
                title: 'Purchase Order',
                subtitle: 'Cocokkan barang datang dengan pesanan asli'),
            const SizedBox(height: 12),
            ..._orders.map((po) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PoTile(order: po),
                )),
            const SizedBox(height: 24),
            const SectionHeader(
                title: 'Supplier', subtitle: 'Kontak pemasok barang'),
            const SizedBox(height: 12),
            ..._suppliers.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SupplierTile(supplier: s),
                )),
          ],
        ),
      );
}

class _PoTile extends StatelessWidget {
  const _PoTile({required this.order});
  final PurchaseOrder order;

  Color get _statusColor => switch (order.status) {
        PoStatus.draft => AppColors.muted,
        PoStatus.ordered => AppColors.warning,
        PoStatus.received => AppColors.success,
        PoStatus.cancelled => AppColors.danger,
      };

  @override
  Widget build(BuildContext context) => HoverCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _statusColor.withAlpha(18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.local_shipping_rounded,
                color: _statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.id,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 3),
                Text(
                  '${order.items.length} item · Rp ${order.total}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _statusColor.withAlpha(18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(order.statusLabel,
                style: TextStyle(
                    color: _statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800)),
          ),
        ]),
      );
}

class _SupplierTile extends StatelessWidget {
  const _SupplierTile({required this.supplier});
  final Supplier supplier;

  @override
  Widget build(BuildContext context) => HoverCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: AppColors.cyan.withAlpha(20),
            child: const Icon(Icons.factory_rounded,
                color: AppColors.cyan, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(supplier.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                if (supplier.phone.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(supplier.phone,
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                ],
              ],
            ),
          ),
        ]),
      );
}
