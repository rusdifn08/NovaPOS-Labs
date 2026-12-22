import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../dashboard/presentation/app_shell.dart' show PageFrame;
import '../domain/entities/customer.dart';

/// PRD Modul 4 — CRM: Customer Tiering + Offline Points Loyalty.
class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});
  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final _customers = <Customer>[
    const Customer(
        id: 'c1',
        name: 'Budi Santoso',
        phone: '081234567890',
        tier: CustomerTier.vip,
        points: 340,
        totalSpend: 8500000),
    const Customer(
        id: 'c2',
        name: 'Sari Dewi',
        phone: '081298765432',
        tier: CustomerTier.silver,
        points: 120,
        totalSpend: 2400000),
    const Customer(
        id: 'c3',
        name: 'Toko Maju Jaya',
        phone: '081111222333',
        tier: CustomerTier.reseller,
        points: 890,
        totalSpend: 42000000),
  ];

  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'Pelanggan',
        subtitle: 'CRM · Tiering member & poin loyalitas offline',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Pelanggan baru'),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: _customers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _CustomerTile(customer: _customers[i]),
              ),
            ),
          ],
        ),
      );
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.customer});
  final Customer customer;

  Color get _tierColor => switch (customer.tier) {
        CustomerTier.reguler => AppColors.muted,
        CustomerTier.silver => AppColors.cyan,
        CustomerTier.vip => AppColors.violet,
        CustomerTier.reseller => AppColors.warning,
      };

  @override
  Widget build(BuildContext context) => HoverCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: _tierColor.withAlpha(22),
            child: Text(
              customer.name.characters.first,
              style: TextStyle(color: _tierColor, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Flexible(
                    child: Text(customer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                  ),
                  const SizedBox(width: 8),
                  _TierBadge(label: customer.tierLabel, color: _tierColor),
                ]),
                const SizedBox(height: 3),
                Text(
                  '${customer.phone} · ${customer.points} poin · '
                  'diskon ${(customer.tierDiscount * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ]),
      );
}

class _TierBadge extends StatelessWidget {
  const _TierBadge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(70)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 10, fontWeight: FontWeight.w800)),
      );
}
