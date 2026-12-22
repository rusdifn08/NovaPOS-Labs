import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../../shared/atoms/supernova_icons.dart';
import '../../pos/presentation/pos_page.dart';
import '../../inventory/presentation/inventory_page.dart';
import '../../finance/presentation/finance_page.dart';
import '../../crm/presentation/customers_page.dart';
import '../../crm/presentation/promotions_page.dart';
import '../../hrm/presentation/hrm_page.dart';
import '../../purchasing/presentation/purchasing_page.dart';
import '../../hardware/presentation/hardware_page.dart';
import '../../settings/presentation/settings_page.dart';
import '../../sync/presentation/wifi_sync_page.dart';
import 'sidebar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _ShellState();
}

class _ShellState extends State<AppShell> {
  int tab = 0;
  @override
  Widget build(BuildContext c) {
    final p = [
      const DashboardPage(),
      const PosPage(),
      const InventoryPage(),
      const FinancePage(),
      const WifiSyncPage(),
      const CustomersPage(),
      const PromotionsPage(),
      const HrmPage(),
      const PurchasingPage(),
      const HardwarePage(),
      const SettingsPage(),
    ];
    final wide = MediaQuery.sizeOf(c).width >= 800;
    return Scaffold(
        body: Row(children: [
          if (wide)
            ProfessionalSidebar(
                selected: tab, onSelect: (i) => setState(() => tab = i)),
          Expanded(
              child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                    position:
                        Tween(begin: const Offset(0, .02), end: Offset.zero)
                            .animate(anim),
                    child: child)),
            child: KeyedSubtree(key: ValueKey(tab), child: p[tab]),
          ))
        ]),
        bottomNavigationBar: wide
            ? null
            : ProNavBar(
                selected: tab, onSelect: (i) => setState(() => tab = i)));
  }
}

class ProNavBar extends StatelessWidget {
  const ProNavBar({required this.selected, required this.onSelect, super.key});
  final int selected;
  final ValueChanged<int> onSelect;

  // 4 slot utama + tombol "Lainnya" untuk modul sekunder.
  static const _primaryCount = 4;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: AppColors.line)),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withAlpha(14),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        padding: EdgeInsets.only(
            left: 10,
            right: 10,
            top: 10,
            bottom: 10 + MediaQuery.viewPaddingOf(context).bottom),
        child: Row(
          children: [
            ...appNavItems
                .take(_primaryCount)
                .toList()
                .asMap()
                .entries
                .map((e) => Expanded(
                      child: _ProNavTile(
                        item: e.value,
                        active: selected == e.key,
                        onTap: () => onSelect(e.key),
                      ),
                    )),
            Expanded(
              child: _ProNavTile(
                item: const NavItemData(
                  icon: Icons.apps_rounded,
                  label: 'Lainnya',
                  color: AppColors.muted,
                ),
                active: selected >= _primaryCount,
                onTap: () => _showMoreSheet(context),
              ),
            ),
          ],
        ),
      );

  void _showMoreSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            ...appNavItems
                .asMap()
                .entries
                .where((e) => e.key >= _primaryCount)
                .map((e) => ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: e.value.color.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(e.value.icon, color: e.value.color, size: 20),
                      ),
                      title: Text(e.value.label,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      trailing: selected == e.key
                          ? Icon(Icons.check_circle_rounded,
                              color: e.value.color)
                          : null,
                      onTap: () {
                        Navigator.pop(ctx);
                        onSelect(e.key);
                      },
                    )),
          ]),
        ),
      ),
    );
  }
}

class _ProNavTile extends StatefulWidget {
  const _ProNavTile(
      {required this.item, required this.active, required this.onTap});
  final NavItemData item;
  final bool active;
  final VoidCallback onTap;
  @override
  State<_ProNavTile> createState() => _ProNavTileState();
}

class _ProNavTileState extends State<_ProNavTile> {
  bool hovering = false;
  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final active = widget.active;
    final color = active || hovering ? item.color : AppColors.muted;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: active ? 46 : 0,
            height: 4,
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: active ? item.color : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          AnimatedScale(
            scale: active ? 1.12 : (hovering ? 1.06 : 1),
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 44,
              height: 34,
              decoration: BoxDecoration(
                color: active
                    ? item.color.withAlpha(26)
                    : (hovering
                        ? item.color.withAlpha(12)
                        : Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: color, size: 21),
            ),
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              fontSize: 11,
              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
            child: Text(item.label, maxLines: 1),
          ),
        ]),
      ),
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({required this.selected, required this.onSelect, super.key});
  final int selected;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext c) =>
      ProfessionalSidebar(selected: selected, onSelect: onSelect);
}

class PageFrame extends StatelessWidget {
  const PageFrame(
      {required this.title,
      required this.subtitle,
      required this.child,
      this.icon,
      this.accent = AppColors.brand,
      super.key});
  final String title, subtitle;
  final Widget child;
  final IconData? icon;
  final Color accent;
  @override
  Widget build(BuildContext c) {
    final width = MediaQuery.sizeOf(c).width;
    final isCompact = width < 600;
    return Column(children: [
      Padding(
        padding: isCompact
            ? const EdgeInsets.fromLTRB(16, 12, 16, 10)
            : const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Container(
          padding: isCompact
              ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
              : const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, AppColors.paleBlue.withAlpha(120)],
            ),
            borderRadius: BorderRadius.circular(isCompact ? 16 : 20),
            border: Border.all(color: AppColors.line),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withAlpha(12),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(children: [
            if (icon != null) ...[
              Container(
                width: isCompact ? 40 : 50,
                height: isCompact ? 40 : 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [accent, accent.withAlpha(170)],
                  ),
                  borderRadius: BorderRadius.circular(isCompact ? 12 : 16),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withAlpha(70),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(icon,
                    color: Colors.white, size: isCompact ? 20 : 24),
              ),
              SizedBox(width: isCompact ? 10 : 16),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isCompact ? 17 : 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      letterSpacing: -.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: isCompact ? 11 : 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 8 : 12, vertical: isCompact ? 5 : 8),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(20),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.success.withAlpha(60)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.wifi_rounded,
                    color: AppColors.success, size: 14),
                if (!isCompact) ...[
                  const SizedBox(width: 5),
                  const Text('Offline siap',
                      style: TextStyle(
                          color: AppColors.success,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700)),
                ],
              ]),
            ),
          ]),
        ),
      ),
      Expanded(child: child),
    ]);
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _selectedPeriod = 'today';

  // Per-period data model
  static const Map<String, _DashboardPeriodData> _periodData = {
    'today': _DashboardPeriodData(
      label: 'Hari Ini',
      omzet: 'Rp 12.480.000',
      omzetChange: '+18,4% vs kemarin',
      transactions: '248 transaksi',
      trxChange: '+12,8% vs kemarin',
      soldItems: '1.284 item',
      soldChange: '+8,2% vs kemarin',
      lowStock: '12 produk',
      stockChange: 'Perlu restock segera',
      omzetSparkline: [12, 16, 20, 18, 26, 32, 38, 34, 46, 55],
      trxSparkline: [10, 14, 18, 16, 22, 28, 26, 32, 36],
      soldSparkline: [40, 60, 75, 70, 90, 115, 130, 120, 155],
      stockSparkline: [20, 18, 16, 15, 14, 13, 12, 12],
      chartValues: [3.2, 4.8, 4.1, 5.6, 6.2, 7.8, 8.5],
      chartLabels: ['08:00', '10:00', '12:00', '14:00', '16:00', '18:00', '21:00'],
    ),
    'yesterday': _DashboardPeriodData(
      label: 'Kemarin',
      omzet: 'Rp 10.540.000',
      omzetChange: '-4,2% vs H-2',
      transactions: '215 transaksi',
      trxChange: '-3,1% vs H-2',
      soldItems: '1.092 item',
      soldChange: '-2,4% vs H-2',
      lowStock: '14 produk',
      stockChange: '2 item dipesan',
      omzetSparkline: [15, 14, 18, 22, 20, 25, 27, 24, 28],
      trxSparkline: [12, 15, 14, 18, 19, 21, 23, 22],
      soldSparkline: [45, 55, 65, 72, 80, 88, 82, 95],
      stockSparkline: [17, 16, 15, 14, 14],
      chartValues: [2.8, 3.9, 4.5, 4.2, 5.1, 6.4, 6.9],
      chartLabels: ['08:00', '10:00', '12:00', '14:00', '16:00', '18:00', '21:00'],
    ),
    'week': _DashboardPeriodData(
      label: '7 Hari Terakhir',
      omzet: 'Rp 78.920.000',
      omzetChange: '+14,6% vs pekan lalu',
      transactions: '1.642 transaksi',
      trxChange: '+9,4% vs pekan lalu',
      soldItems: '8.540 item',
      soldChange: '+11,2% vs pekan lalu',
      lowStock: '12 produk',
      stockChange: 'Stabil terkendali',
      omzetSparkline: [9.2, 10.5, 11.2, 10.8, 11.9, 12.8, 12.5],
      trxSparkline: [190, 210, 225, 205, 238, 260, 248],
      soldSparkline: [980, 1100, 1150, 1050, 1220, 1350, 1284],
      stockSparkline: [18, 17, 15, 14, 13, 12, 12],
      chartValues: [9.2, 10.5, 11.2, 10.8, 11.9, 12.8, 12.5],
      chartLabels: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
    ),
    'month': _DashboardPeriodData(
      label: 'Bulan Ini',
      omzet: 'Rp 312.450.000',
      omzetChange: '+22,1% vs bln lalu',
      transactions: '6.890 transaksi',
      trxChange: '+15,3% vs bln lalu',
      soldItems: '36.140 item',
      soldChange: '+18,7% vs bln lalu',
      lowStock: '9 produk',
      stockChange: '3 item restock',
      omzetSparkline: [60, 68, 72, 85, 92, 105, 115, 130],
      trxSparkline: [1400, 1550, 1680, 1820, 1950],
      soldSparkline: [7000, 7800, 8400, 9100, 9800],
      stockSparkline: [25, 21, 18, 14, 12, 9],
      chartValues: [68.0, 74.5, 82.0, 87.9],
      chartLabels: ['Mgg 1', 'Mgg 2', 'Mgg 3', 'Mgg 4'],
    ),
    'year': _DashboardPeriodData(
      label: 'Tahun Ini',
      omzet: 'Rp 2.418.000.000',
      omzetChange: '+38,5% YTD',
      transactions: '54.200 transaksi',
      trxChange: '+28,0% YTD',
      soldItems: '284.500 item',
      soldChange: '+32,4% YTD',
      lowStock: '12 produk',
      stockChange: 'Turnover sehat',
      omzetSparkline: [120, 145, 160, 180, 195, 210, 230, 245],
      trxSparkline: [3200, 3600, 4100, 4500, 4900, 5200],
      soldSparkline: [16000, 18500, 21000, 23500, 26000],
      stockSparkline: [30, 25, 22, 18, 15, 12],
      chartValues: [145.0, 162.0, 178.0, 192.0, 210.0, 225.0, 248.0],
      chartLabels: ['Jan', 'Mar', 'Mei', 'Jul', 'Sep', 'Nov', 'Des'],
    ),
  };

  void _showRevenueBreakdown(BuildContext context, _DashboardPeriodData data) {
    showDialog(
      context: context,
      builder: (_) => ProDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.brand.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const SupernovaIcon(
                type: SupernovaIconType.revenue,
                size: 22,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail & Analisis Omzet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Periode: ${data.label} · Total: ${data.omzet}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Highlight Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.brand.withAlpha(20), AppColors.cyan.withAlpha(20)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.brand.withAlpha(40)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.insights_rounded, color: AppColors.brand, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Penyumbang Terbesar Omzet',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                            Text(
                              'Kategori Makanan Instan & Sembako mendominasi 54.8% dari total pemasukan periode ini.',
                              style: TextStyle(color: AppColors.ink.withAlpha(190), fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Category Breakdown
                const Text(
                  'Kontribusi Omzet per Kategori',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                const SizedBox(height: 10),
                _CategoryProgressRow(
                  name: 'Makanan Instan & Sembako',
                  amount: 'Rp 6.840.000',
                  percent: 0.548,
                  color: AppColors.brand,
                ),
                _CategoryProgressRow(
                  name: 'Minuman Dingin & Botol',
                  amount: 'Rp 3.120.000',
                  percent: 0.250,
                  color: AppColors.cyan,
                ),
                _CategoryProgressRow(
                  name: 'Snack & Biskuit Gurih',
                  amount: 'Rp 1.620.000',
                  percent: 0.130,
                  color: AppColors.warning,
                ),
                _CategoryProgressRow(
                  name: 'Rokok & Personal Care',
                  amount: 'Rp 900.000',
                  percent: 0.072,
                  color: AppColors.violet,
                ),

                const SizedBox(height: 18),
                const Text(
                  'Top 5 Produk Omzet Tertinggi',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                const SizedBox(height: 8),
                _TopProductRow(
                  rank: 1,
                  name: 'Indomie Goreng Spesial',
                  volume: '425 pcs terjual',
                  revenue: 'Rp 1.487.500',
                ),
                _TopProductRow(
                  rank: 2,
                  name: 'Aqua Air Mineral 600ml',
                  volume: '230 botol terjual',
                  revenue: 'Rp 1.150.000',
                ),
                _TopProductRow(
                  rank: 3,
                  name: 'Ultra Milk Cokelat 250ml',
                  volume: '120 kotak terjual',
                  revenue: 'Rp 840.000',
                ),
                _TopProductRow(
                  rank: 4,
                  name: 'Kopi Kenangan Mantan Ready to Drink',
                  volume: '52 botol terjual',
                  revenue: 'Rp 780.000',
                ),
                _TopProductRow(
                  rank: 5,
                  name: 'Chitato Sapi Panggang 68g',
                  volume: '68 bungkus terjual',
                  revenue: 'Rp 680.000',
                ),

                const SizedBox(height: 16),
                // Payment Method Breakdown
                const Text(
                  'Distribusi Metode Pembayaran',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _PaymentPill(
                        label: 'QRIS / E-Wallet',
                        share: '58%',
                        amount: 'Rp 7,23Jt',
                        color: AppColors.brand,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PaymentPill(
                        label: 'Tunai (Cash)',
                        share: '32%',
                        amount: 'Rp 3,99Jt',
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PaymentPill(
                        label: 'Kartu Debit/Kredit',
                        share: '10%',
                        amount: 'Rp 1,25Jt',
                        color: AppColors.violet,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup Analisis'),
          ),
        ],
      ),
    );
  }

  void _showTransactionBreakdown(BuildContext context, _DashboardPeriodData data) {
    showDialog(
      context: context,
      builder: (_) => ProDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.violet.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const SupernovaIcon(
                type: SupernovaIconType.transactions,
                size: 22,
                color: AppColors.violet,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Analisis Transaksi & Kasir',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Periode: ${data.label} · Total: ${data.transactions}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StatGridTile(
                title: 'Rata-rata Keranjang (Basket Size)',
                value: 'Rp 50.322 / struk',
                subtitle: '+5.4% dari rata-rata minggu lalu',
                icon: Icons.shopping_basket_outlined,
                color: AppColors.brand,
              ),
              const SizedBox(height: 10),
              _StatGridTile(
                title: 'Kecepatan Layanan Kasir',
                value: '38 detik / pelanggan',
                subtitle: 'Optimal (Target: < 45 detik)',
                icon: Icons.speed_rounded,
                color: AppColors.success,
              ),
              const SizedBox(height: 10),
              _StatGridTile(
                title: 'Proporsi Member vs Non-Member',
                value: '68% Member · 32% Tamu',
                subtitle: '169 struk poin loyalitas dikumpulkan',
                icon: Icons.card_membership_rounded,
                color: AppColors.violet,
              ),
              const SizedBox(height: 10),
              _StatGridTile(
                title: 'Jam Puncak Transaksi (Peak Hours)',
                value: '12:00 - 13:30 & 19:00 - 20:30',
                subtitle: 'Puncak antrean pada jam makan siang & malam',
                icon: Icons.access_time_rounded,
                color: AppColors.warning,
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showProductsBreakdown(BuildContext context, _DashboardPeriodData data) {
    showDialog(
      context: context,
      builder: (_) => ProDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.cyan.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const SupernovaIcon(
                type: SupernovaIconType.productsSold,
                size: 22,
                color: AppColors.cyan,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Analisis Volume Produk Terjual',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Periode: ${data.label} · Total: ${data.soldItems}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CategoryProgressRow(
                name: 'Kategori Makanan Instan',
                amount: '584 item',
                percent: 0.455,
                color: AppColors.cyan,
              ),
              _CategoryProgressRow(
                name: 'Kategori Minuman Dingin',
                amount: '392 item',
                percent: 0.305,
                color: AppColors.brand,
              ),
              _CategoryProgressRow(
                name: 'Kategori Snack & Biskuit',
                amount: '210 item',
                percent: 0.164,
                color: AppColors.warning,
              ),
              _CategoryProgressRow(
                name: 'Kategori Personal & Sembako',
                amount: '98 item',
                percent: 0.076,
                color: AppColors.violet,
              ),
              const Divider(height: 24),
              Row(
                children: const [
                  Icon(Icons.thumb_up_alt_outlined, color: AppColors.success, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Semua produk memiliki perputaran inventori (turnover rate) sangat cepat dengan resiko retur 0%.',
                      style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showLowStockBreakdown(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => ProDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.warning.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const SupernovaIcon(
                type: SupernovaIconType.lowStock,
                size: 22,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Peringatan Stok Menipis (Critical Stock)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Produk dengan stok di bawah ambang batas minimum',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LowStockItemRow(
                name: 'Chitato Sapi Panggang 68g',
                sku: 'SNK-CHT-01',
                currentStock: 4,
                safetyStock: 15,
                isUrgent: true,
              ),
              _LowStockItemRow(
                name: 'Ultra Milk Full Cream 250ml',
                sku: 'DRK-UMF-02',
                currentStock: 5,
                safetyStock: 20,
                isUrgent: true,
              ),
              _LowStockItemRow(
                name: 'Kopi Kapal Api Spesial 65g',
                sku: 'COF-KPA-03',
                currentStock: 8,
                safetyStock: 25,
                isUrgent: false,
              ),
              _LowStockItemRow(
                name: 'Teh Botol Sosro Kotak 250ml',
                sku: 'DRK-TBS-04',
                currentStock: 10,
                safetyStock: 24,
                isUrgent: false,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Membuka Purchase Order untuk restock 4 produk kritis...'),
                  backgroundColor: AppColors.brand,
                ),
              );
            },
            icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
            label: const Text('Buat PO Restock'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 600;
    final current = _periodData[_selectedPeriod] ?? _periodData['today']!;

    return PageFrame(
      title: 'Ringkasan bisnis',
      subtitle: 'Selamat pagi, Andi. Berikut performa toko Anda.',
      icon: Icons.grid_view_rounded,
      accent: AppColors.violet,
      child: ListView(
        padding: isCompact
            ? const EdgeInsets.fromLTRB(16, 6, 16, 20)
            : const EdgeInsets.all(28),
        children: [
          // Filter Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Text(
                  'Periode:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(width: 10),
                _FilterChip(
                  label: 'Hari Ini',
                  active: _selectedPeriod == 'today',
                  onTap: () => setState(() => _selectedPeriod = 'today'),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Kemarin',
                  active: _selectedPeriod == 'yesterday',
                  onTap: () => setState(() => _selectedPeriod = 'yesterday'),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: '7 Hari Terakhir',
                  active: _selectedPeriod == 'week',
                  onTap: () => setState(() => _selectedPeriod = 'week'),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Bulan Ini',
                  active: _selectedPeriod == 'month',
                  onTap: () => setState(() => _selectedPeriod = 'month'),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Tahun Ini',
                  active: _selectedPeriod == 'year',
                  onTap: () => setState(() => _selectedPeriod = 'year'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4 Metric Cards with custom SVG icons and micro sparklines
          LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth > 850 ? 4 : 2;
            final ratio = constraints.maxWidth < 420
                ? 1.25
                : (constraints.maxWidth < 850 ? 1.5 : 1.7);
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: isCompact ? 10 : 14,
              mainAxisSpacing: isCompact ? 10 : 14,
              childAspectRatio: ratio,
              children: [
                MetricCard(
                  label: 'Omzet ${current.label.toLowerCase()}',
                  value: current.omzet,
                  customIcon: _MetricIcon(type: SupernovaIconType.revenue, color: AppColors.brand),
                  color: AppColors.brand,
                  change: current.omzetChange,
                  subtitle: 'Klik untuk breakdown produk',
                  sparklineData: current.omzetSparkline,
                  onTap: () => _showRevenueBreakdown(context, current),
                ),
                MetricCard(
                  label: 'Total transaksi',
                  value: current.transactions,
                  customIcon: _MetricIcon(type: SupernovaIconType.transactions, color: AppColors.violet),
                  color: AppColors.violet,
                  change: current.trxChange,
                  subtitle: 'Klik analisis keranjang & kasir',
                  sparklineData: current.trxSparkline,
                  onTap: () => _showTransactionBreakdown(context, current),
                ),
                MetricCard(
                  label: 'Produk terjual',
                  value: current.soldItems,
                  customIcon: _MetricIcon(type: SupernovaIconType.productsSold, color: AppColors.cyan),
                  color: AppColors.cyan,
                  change: current.soldChange,
                  subtitle: 'Klik untuk sebaran kategori',
                  sparklineData: current.soldSparkline,
                  onTap: () => _showProductsBreakdown(context, current),
                ),
                MetricCard(
                  label: 'Stok menipis',
                  value: current.lowStock,
                  customIcon: _MetricIcon(type: SupernovaIconType.lowStock, color: AppColors.warning),
                  color: AppColors.warning,
                  change: current.stockChange,
                  subtitle: 'Klik tindakan restock cepat',
                  sparklineData: current.stockSparkline,
                  onTap: () => _showLowStockBreakdown(context),
                ),
              ],
            );
          }),

          const SizedBox(height: 18),

          // High-End Sales Performance Chart Card
          HoverCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Performa penjualan',
                  subtitle: 'Omzet grafik tren (${current.label})',
                  action: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.brand.withAlpha(16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.brand,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Grafik Real-time',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brand,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 200,
                  child: CustomPaint(
                    painter: _EnhancedChartPainter(
                      values: current.chartValues,
                      labels: current.chartLabels,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Recent Activities Card
          HoverCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SectionHeader(
                  title: 'Aktivitas terbaru',
                  subtitle: 'Update transaksi terkini dan event toko',
                ),
                SizedBox(height: 16),
                _Activity(
                  icon: Icons.check_circle_rounded,
                  color: AppColors.success,
                  title: 'Transaksi kasir berhasil',
                  detail: 'INV-2024-0821 · 2 menit lalu · Rp 74.000 (QRIS)',
                ),
                _Activity(
                  icon: Icons.inventory_2_rounded,
                  color: AppColors.warning,
                  title: 'Stok menipis terdeteksi',
                  detail: 'Chitato Sapi Panggang · Sisa 4 bungkus di etalase',
                ),
                _Activity(
                  icon: Icons.person_add_rounded,
                  color: AppColors.brand,
                  title: 'Pelanggan baru terdaftar',
                  detail: 'Member Gold · Ibu Rina (0812-xxxx-9821)',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.brand : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.brand : AppColors.line,
            width: 1.2,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.brand.withAlpha(50),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class _DashboardPeriodData {
  const _DashboardPeriodData({
    required this.label,
    required this.omzet,
    required this.omzetChange,
    required this.transactions,
    required this.trxChange,
    required this.soldItems,
    required this.soldChange,
    required this.lowStock,
    required this.stockChange,
    required this.omzetSparkline,
    required this.trxSparkline,
    required this.soldSparkline,
    required this.stockSparkline,
    required this.chartValues,
    required this.chartLabels,
  });

  final String label;
  final String omzet;
  final String omzetChange;
  final String transactions;
  final String trxChange;
  final String soldItems;
  final String soldChange;
  final String lowStock;
  final String stockChange;
  final List<double> omzetSparkline;
  final List<double> trxSparkline;
  final List<double> soldSparkline;
  final List<double> stockSparkline;
  final List<double> chartValues;
  final List<String> chartLabels;
}

class _CategoryProgressRow extends StatelessWidget {
  const _CategoryProgressRow({
    required this.name,
    required this.amount,
    required this.percent,
    required this.color,
  });

  final String name;
  final String amount;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              Text(
                '$amount (${(percent * 100).toStringAsFixed(1)}%)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: color),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: AppColors.paleBlue,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopProductRow extends StatelessWidget {
  const _TopProductRow({
    required this.rank,
    required this.name,
    required this.volume,
    required this.revenue,
  });

  final int rank;
  final String name;
  final String volume;
  final String revenue;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.paleBlue.withAlpha(90),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: rank <= 3 ? AppColors.brand : AppColors.muted,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$rank',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(volume, style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
              ],
            ),
          ),
          Text(
            revenue,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.brand),
          ),
        ],
      ),
    );
  }
}

class _PaymentPill extends StatelessWidget {
  const _PaymentPill({
    required this.label,
    required this.share,
    required this.amount,
    required this.color,
  });

  final String label;
  final String share;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color),
            maxLines: 1,
          ),
          const SizedBox(height: 2),
          Text(
            share,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color),
          ),
          Text(
            amount,
            style: const TextStyle(fontSize: 10, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _StatGridTile extends StatelessWidget {
  const _StatGridTile({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(35)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                Text(value, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                Text(subtitle, style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LowStockItemRow extends StatelessWidget {
  const _LowStockItemRow({
    required this.name,
    required this.sku,
    required this.currentStock,
    required this.safetyStock,
    required this.isUrgent,
  });

  final String name;
  final String sku;
  final int currentStock;
  final int safetyStock;
  final bool isUrgent;

  @override
  Widget build(BuildContext context) {
    final color = isUrgent ? AppColors.danger : AppColors.warning;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(35)),
      ),
      child: Row(
        children: [
          Icon(isUrgent ? Icons.error_outline : Icons.warning_amber_rounded, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                Text('$sku · Batas minimum: $safetyStock', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Sisa $currentStock unit',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                  Text(detail, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _EnhancedChartPainter extends CustomPainter {
  const _EnhancedChartPainter({
    required this.values,
    required this.labels,
  });

  final List<double> values;
  final List<String> labels;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final bottomPadding = 24.0;
    final graphHeight = size.height - bottomPadding;
    final width = size.width;

    // Background horizontal grid lines
    final gridPaint = Paint()
      ..color = AppColors.line.withAlpha(120)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= 3; i++) {
      final y = graphHeight * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(width, y), gridPaint);
    }

    // Min and Max calculation
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final minVal = values.reduce((a, b) => a < b ? a : b);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * width;
      final normalized = (values[i] - minVal) / range;
      final y = graphHeight * 0.85 - (normalized * graphHeight * 0.7);
      points.add(Offset(x, y));
    }

    // Draw Smooth Bezier Path
    final path = Path();
    path.moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      path.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    // Area Fill Gradient
    final fillPath = Path.from(path)
      ..lineTo(width, graphHeight)
      ..lineTo(0, graphHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.brand.withAlpha(65),
          AppColors.brand.withAlpha(0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, graphHeight))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Stroke Path
    final strokePaint = Paint()
      ..color = AppColors.brand
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, strokePaint);

    // Data points & bottom text labels
    final dotPaint = Paint()..color = AppColors.brand..style = PaintingStyle.fill;
    final dotOuterPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;

    final textStyle = const TextStyle(color: AppColors.muted, fontSize: 10.5, fontWeight: FontWeight.w600);

    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      canvas.drawCircle(pt, 5.0, dotOuterPaint);
      canvas.drawCircle(pt, 3.2, dotPaint);

      if (i < labels.length) {
        final textPainter = TextPainter(
          text: TextSpan(text: labels[i], style: textStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(
          canvas,
          Offset(pt.dx - (textPainter.width / 2).clamp(0, width), graphHeight + 6),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EnhancedChartPainter oldDelegate) => true;
}

class _MetricIcon extends StatelessWidget {
  const _MetricIcon({required this.type, required this.color});
  final SupernovaIconType type;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: AppGradients.of(color),
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.glow(color, strength: .55),
      ),
      child: Center(
        child: SupernovaIcon(type: type, size: 21, color: Colors.white),
      ),
    );
  }
}

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext c) => PageFrame(
      title: title,
      subtitle: 'Modul enterprise siap dikembangkan.',
      child: const Center(
          child: Text('Fondasi navigasi aktif.',
              style: TextStyle(color: AppColors.muted))));
}
