import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../dashboard/presentation/app_shell.dart' show PageFrame;
import '../domain/entities/promotion.dart';

/// PRD Modul 4 — Mix & Match Promotions / Happy Hour.
class PromotionsPage extends StatelessWidget {
  const PromotionsPage({super.key});

  static final _promos = <Promotion>[
    Promotion(
      id: 'p1',
      name: 'Happy Hour 22:00–24:00',
      type: PromoType.percentage,
      value: 50,
      minPurchase: 50000,
    ),
    Promotion(
      id: 'p2',
      name: 'Diskon Member Silver',
      type: PromoType.percentage,
      value: 2,
    ),
    Promotion(
      id: 'p3',
      name: 'Beli 2 Sabun Gratis 1 Sikat',
      type: PromoType.buyXGetY,
      value: 1,
    ),
    Promotion(
      id: 'p4',
      name: 'Potongan Rp 25.000 min. Rp 250.000',
      type: PromoType.nominal,
      value: 25000,
      minPurchase: 250000,
    ),
  ];

  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'Promosi',
        subtitle: 'Mix & match, happy hour, dan dynamic pricing',
        child: ListView.separated(
          itemCount: _promos.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _PromoTile(promo: _promos[i]),
        ),
      );
}

class _PromoTile extends StatelessWidget {
  const _PromoTile({required this.promo});
  final Promotion promo;

  IconData get _icon => switch (promo.type) {
        PromoType.percentage => Icons.percent_rounded,
        PromoType.nominal => Icons.payments_rounded,
        PromoType.buyXGetY => Icons.redeem_rounded,
      };

  @override
  Widget build(BuildContext context) => HoverCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.brand.withAlpha(18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: AppColors.brand, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(promo.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 3),
                Text(
                  promo.minPurchase > 0
                      ? 'Min. belanja Rp ${promo.minPurchase}'
                      : 'Tanpa minimum belanja',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch(
            value: promo.active,
            onChanged: (_) {},
            activeThumbColor: AppColors.brand,
          ),
        ]),
      );
}
