import 'package:flutter/material.dart';
import '../../../shared/atoms/supernova_logo.dart';
import '../../../core/config/store_settings.dart';

class NavItemData {
  const NavItemData({
    required this.icon,
    required this.label,
    required this.color,
    this.badge,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String? badge;
}

/// Daftar navigasi utama dengan warna ikon berbeda-beda secara profesional
final List<NavItemData> appNavItems = [
  const NavItemData(
    icon: Icons.grid_view_rounded,
    label: 'Ringkasan',
    color: Color(0xFF6366F1), // Electric Indigo
  ),
  const NavItemData(
    icon: Icons.point_of_sale_rounded,
    label: 'Kasir',
    color: Color(0xFF10B981), // Vibrant Emerald
    badge: 'POS',
  ),
  const NavItemData(
    icon: Icons.inventory_2_rounded,
    label: 'Inventori',
    color: Color(0xFFF59E0B), // Warm Amber
  ),
  const NavItemData(
    icon: Icons.insights_rounded,
    label: 'Laporan',
    color: Color(0xFF0EA5E9), // Sky Blue
  ),
  const NavItemData(
    icon: Icons.wifi_tethering_rounded,
    label: 'WiFi Sync Hub',
    color: Color(0xFF8B5CF6), // Electric Violet (Rust Axum)
    badge: 'LAN',
  ),
  const NavItemData(
    icon: Icons.people_rounded,
    label: 'Pelanggan',
    color: Color(0xFFEC4899), // Rose Pink
  ),
  const NavItemData(
    icon: Icons.local_offer_rounded,
    label: 'Promosi',
    color: Color(0xFFEF4444), // Crimson Red
  ),
  const NavItemData(
    icon: Icons.badge_rounded,
    label: 'Karyawan',
    color: Color(0xFF0F4C81), // Trust Blue
  ),
  const NavItemData(
    icon: Icons.local_shipping_rounded,
    label: 'Pembelian',
    color: Color(0xFF334155), // Slate Steel
  ),
  const NavItemData(
    icon: Icons.print_rounded,
    label: 'Perangkat',
    color: Color(0xFF14B8A6), // Teal
  ),
  const NavItemData(
    icon: Icons.tune_rounded,
    label: 'Pengaturan',
    color: Color(0xFF475569), // Enterprise Slate
  ),
];

/// Sidebar Enterprise Supernova POS:
/// - Header SVG logo & branding interaktif
/// - Ikon warna-warni spesifik per modul dengan teks abu netral
/// - Animasi hover lembut, glowing accent, left pill indicator
/// - Tombol cepat Pengaturan toko
/// - Kartu Karyawan & Jabatan berwarna di bagian paling bawah
class ProfessionalSidebar extends StatelessWidget {
  const ProfessionalSidebar({
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 268,
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          right: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withAlpha(10),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. BRANDING HEADER DENGAN SVG LOGO
          _buildBrandHeader(context),

          const SizedBox(height: 12),

          // 2. LABEL DAFTAR MODUL
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'MODUL UTAMA POS',
                    style: TextStyle(
                      fontFamily: 'Jakarta',
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'OFFLINE',
                    style: TextStyle(
                      fontFamily: 'Jakarta',
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // 3. MENU LIST DENGAN WARNA IKON BERBEDA & TEKS ABU
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              itemCount: appNavItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 3),
              itemBuilder: (context, index) {
                final item = appNavItems[index];
                return _SidebarNavTile(
                  item: item,
                  isSelected: selected == index,
                  onTap: () => onSelect(index),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // 4. KARTU PROFIL KARYAWAN & JABATAN DI BAGIAN BAWAH
          _buildEmployeeCard(context),
        ],
      ),
    );
  }

  Widget _buildBrandHeader(BuildContext context) {
    return ValueListenableBuilder<StoreSettings>(
      valueListenable: StoreSettingsController.instance,
      builder: (context, settings, _) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: SupernovaLogo(size: 36, showTagline: false),
                  ),
                  const SizedBox(width: 8),
                  // Tombol Quick Setting di Header
                  Tooltip(
                    message: 'Buka Pengaturan Toko',
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: () => onSelect(10), // Index 10 = Pengaturan
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Icon(
                            Icons.settings_rounded,
                            size: 18,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Card preview nama toko
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        settings.storeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Jakarta',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmployeeCard(BuildContext context) {
    return ValueListenableBuilder<StoreSettings>(
      valueListenable: StoreSettingsController.instance,
      builder: (context, settings, _) {
        final initials = settings.cashierName.isNotEmpty
            ? settings.cashierName
                .split(' ')
                .take(2)
                .map((e) => e.isNotEmpty ? e[0] : '')
                .join()
                .toUpperCase()
            : 'AP';

        return Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0F172A),
                Color(0xFF1E293B),
                Color(0xFF1E3A8A),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E3A8A).withAlpha(70),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: Colors.white.withAlpha(25),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Avatar Initial Karyawan dengan ring warna
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF38BDF8), Color(0xFF6366F1)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF38BDF8).withAlpha(80),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontFamily: 'Jakarta',
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.cashierName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Jakarta',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          settings.cashierRole,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Jakarta',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF93C5FD),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => onSelect(10), // Ke tab Pengaturan Karyawan
                    icon: const Icon(Icons.edit_rounded,
                        size: 16, color: Color(0xFF94A3B8)),
                    tooltip: 'Edit Profil Kasir',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(color: Colors.white12, height: 1),
              const SizedBox(height: 6),
              // Status Shift Aktif
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${settings.cashierShift} • Aktif',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Jakarta',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6EE7B7),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'PIN Aktif',
                    style: TextStyle(
                      fontFamily: 'Jakarta',
                      fontSize: 9.5,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Item Navigasi Sidebar dengan animasi hover, ikon warna berbeda,
/// dan teks abu netral
class _SidebarNavTile extends StatefulWidget {
  const _SidebarNavTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final NavItemData item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isSelected = widget.isSelected;
    final itemColor = item.color;

    // Teks tetap abu netral (#64748B), tetapi berubah kontras saat hover atau terpilih (#0F172A)
    final textColor = isSelected
        ? const Color(0xFF0F172A)
        : (_isHovered ? const Color(0xFF1E293B) : const Color(0xFF64748B));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? itemColor.withAlpha(22)
                : (_isHovered ? itemColor.withAlpha(12) : Colors.transparent),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? itemColor.withAlpha(45) : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Left selection indicator pill
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: isSelected ? 3.5 : 0,
                height: isSelected ? 22 : 0,
                margin: EdgeInsets.only(right: isSelected ? 8 : 0),
                decoration: BoxDecoration(
                  color: itemColor,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: itemColor.withAlpha(120),
                            blurRadius: 6,
                            offset: const Offset(1, 0),
                          ),
                        ]
                      : null,
                ),
              ),

              // Ikon dengan warna spesifik per modul
              AnimatedScale(
                scale: isSelected ? 1.08 : (_isHovered ? 1.05 : 1.0),
                duration: const Duration(milliseconds: 160),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? itemColor
                        : (_isHovered
                            ? itemColor.withAlpha(30)
                            : itemColor.withAlpha(18)),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: itemColor.withAlpha(80),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    item.icon,
                    size: 19,
                    color: isSelected ? Colors.white : itemColor,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Label menu dengan teks abu yang tetap kontras
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontFamily: 'Jakarta',
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: textColor,
                    letterSpacing: 0.1,
                  ),
                ),
              ),

              // Optional badge (e.g. POS, LAN)
              if (item.badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? itemColor
                        : itemColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.badge!,
                    style: TextStyle(
                      fontFamily: 'Jakarta',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : itemColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
