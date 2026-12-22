import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../../core/config/store_settings.dart';
import '../../../core/backend/lan_sync_hub.dart';
import '../../../core/backend/lan_device_discovery.dart';
import '../../../core/backend/sync_manager.dart';
import '../../dashboard/presentation/app_shell.dart' show PageFrame;

/// Halaman Jaringan WiFi Lokal & Rust Axum Sync Hub
/// Menghubungkan seluruh terminal POS, KDS Dapur, dan Tablet Waiter di jaringan WiFi yang sama
/// secara offline tanpa internet.
class WifiSyncPage extends StatefulWidget {
  const WifiSyncPage({super.key});

  @override
  State<WifiSyncPage> createState() => _WifiSyncPageState();
}

class _WifiSyncPageState extends State<WifiSyncPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarCtrl;
  final TextEditingController _broadcastCtrl = TextEditingController();
  String _selectedAutoSyncInterval = '15 Detik';
  String _selectedConflictPolicy = 'Data Terbaru Menang';

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Otomatis putar radar saat memindai
    LanDeviceDiscovery.instance.scanningNotifier.addListener(_onScanningChanged);

    // Pastikan server & discovery aktif saat masuk halaman
    LanSyncHub.instance.startServer();
    LanDeviceDiscovery.instance.startDiscovery();
  }

  void _onScanningChanged() {
    if (LanDeviceDiscovery.instance.isScanning) {
      if (!_radarCtrl.isAnimating) _radarCtrl.repeat();
    } else {
      _radarCtrl.stop();
      _radarCtrl.reset();
    }
  }

  @override
  void dispose() {
    LanDeviceDiscovery.instance.stopDiscovery();
    LanDeviceDiscovery.instance.scanningNotifier.removeListener(_onScanningChanged);
    _radarCtrl.dispose();
    _broadcastCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 650;

    return PageFrame(
      title: 'WiFi & Rust Sync Hub',
      subtitle: 'Sinkronisasi offline multi-terminal via jaringan WiFi lokal',
      icon: Icons.wifi_tethering_rounded,
      accent: AppColors.violet,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          isCompact ? 16 : 24,
          8,
          isCompact ? 16 : 24,
          36,
        ),
        children: [
          // 1. Hero Card: Server & Network Status
          _buildNetworkStatusHero(isCompact),

          const SizedBox(height: 20),

          // 2. Pusat Kontrol Sinkronisasi Data (Bulk Sync & Conflict Resolution)
          _buildSyncControlCenter(isCompact),

          const SizedBox(height: 24),

          // 3. Discovered & Connected WiFi Peers Section
          _buildDiscoveredPeersSection(isCompact),

          const SizedBox(height: 24),

          // 4. Quick Broadcast Notification Section
          _buildBroadcastSection(isCompact),

          const SizedBox(height: 24),

          // 5. Real-time Live Log & WebSocket Audit Trail
          _buildLiveAuditLogsSection(isCompact),
        ],
      ),
    );
  }

  // ==========================================
  // 1. HERO CARD: SERVER & NETWORK STATUS
  // ==========================================
  Widget _buildNetworkStatusHero(bool isCompact) {
    return ValueListenableBuilder<StoreSettings>(
      valueListenable: StoreSettingsController.instance,
      builder: (context, settings, _) {
        final hub = LanSyncHub.instance;
        return ValueListenableBuilder<bool>(
          valueListenable: hub.runningNotifier,
          builder: (context, isRunning, _) {
            return Container(
              padding: EdgeInsets.all(isCompact ? 16 : 22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF1E293B),
                    Color(0xFF312E81),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withAlpha(50),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withAlpha(35),
                  width: 1.2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Engine badge, Running status, and Role Badge
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isRunning
                              ? const Color(0xFF10B981).withAlpha(40)
                              : Colors.red.withAlpha(40),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isRunning
                                ? const Color(0xFF10B981)
                                : Colors.redAccent,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: isRunning
                                    ? const Color(0xFF10B981)
                                    : Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              isRunning
                                  ? 'RUST AXUM OFFLINE HUB : AKTIF'
                                  : 'SERVER NON-AKTIF',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: isRunning
                                    ? const Color(0xFF6EE7B7)
                                    : const Color(0xFFFCA5A5),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => _showChangeRoleDialog(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.white.withAlpha(40)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.badge_rounded,
                                  size: 14, color: Colors.white70),
                              const SizedBox(width: 6),
                              Text(
                                'Peran: ${settings.nodeRole}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.edit_rounded,
                                  size: 12, color: Colors.white54),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Alamat Endpoint Jaringan Lokal (LAN WiFi):',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF94A3B8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${hub.serverUrl}  •  UDP Broadcast: ${settings.discoveryPort}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Courier',
                            color: Color(0xFF38BDF8),
                            letterSpacing: 0.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Salin URL Endpoint',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: hub.serverUrl));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Alamat URL Server disalin ke clipboard!'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded,
                            size: 18, color: Color(0xFF38BDF8)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 12),

                  // Bottom Row: Stats & Quick Action Buttons
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Wrap(
                        spacing: 18,
                        runSpacing: 8,
                        children: [
                          _buildStatPill(
                            icon: Icons.store_rounded,
                            label: 'Toko',
                            value: settings.storeName,
                          ),
                          _buildStatPill(
                            icon: Icons.devices_rounded,
                            label: 'WebSocket Client',
                            value: '${hub.connectedClientsCount} Terhubung',
                          ),
                          _buildStatPill(
                            icon: Icons.router_rounded,
                            label: 'Port Hub',
                            value: '${hub.port}',
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _testBackendConnection(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF38BDF8),
                              side: const BorderSide(color: Color(0xFF38BDF8)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                            ),
                            icon: const Icon(Icons.speed_rounded, size: 16),
                            label: const Text('Tes Koneksi'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _showPairingDialog(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                            ),
                            icon: const Icon(Icons.qr_code_2_rounded, size: 16),
                            label: const Text('Kode Pairing QR'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatPill(
      {required IconData icon, required String label, required String value}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFF94A3B8), size: 18),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // 2. SYNC CONTROL CENTER (BULK SYNC & CONFLICT)
  // ==========================================
  Widget _buildSyncControlCenter(bool isCompact) {
    return HoverCard(
      padding: EdgeInsets.all(isCompact ? 16 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Pusat Sinkronisasi Data Dua Arah',
            subtitle: 'Sinkronkan katalog, stok, dan pesanan secara simultan',
            icon: Icons.sync_alt_rounded,
            action: ValueListenableBuilder<bool>(
              valueListenable: SyncManager.instance.isSyncingNotifier,
              builder: (context, syncing, _) {
                return ElevatedButton.icon(
                  onPressed: syncing ? null : () => _bulkSyncAll(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brand,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                  ),
                  icon: syncing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.cloud_sync_rounded, size: 18),
                  label: Text(syncing
                      ? 'Menyinkronkan...'
                      : 'Sinkronkan Semua Sekarang'),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // 3 Metric Badges
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 600;
              return isNarrow
                  ? Column(
                      children: [
                        _buildSyncItemPill(
                          icon: Icons.inventory_2_rounded,
                          color: const Color(0xFFF59E0B),
                          title: 'Katalog & Stok',
                          status: 'Tersedia 24 Produk',
                        ),
                        const SizedBox(height: 8),
                        _buildSyncItemPill(
                          icon: Icons.receipt_long_rounded,
                          color: const Color(0xFF10B981),
                          title: 'Antrean Pesanan & KDS',
                          status: 'Realtime WebSocket',
                        ),
                        const SizedBox(height: 8),
                        _buildSyncItemPill(
                          icon: Icons.settings_suggest_rounded,
                          color: const Color(0xFF6366F1),
                          title: 'Pengaturan & Harga Toko',
                          status: 'Terhubung Master',
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: _buildSyncItemPill(
                            icon: Icons.inventory_2_rounded,
                            color: const Color(0xFFF59E0B),
                            title: 'Katalog & Stok',
                            status: 'Tersedia 24 Produk',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSyncItemPill(
                            icon: Icons.receipt_long_rounded,
                            color: const Color(0xFF10B981),
                            title: 'Antrean Pesanan & KDS',
                            status: 'Realtime WebSocket',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSyncItemPill(
                            icon: Icons.settings_suggest_rounded,
                            color: const Color(0xFF6366F1),
                            title: 'Pengaturan & Harga Toko',
                            status: 'Terhubung Master',
                          ),
                        ),
                      ],
                    );
            },
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          // Controls: Auto Sync & Conflict Resolution
          Wrap(
            spacing: 20,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Interval Auto-Sync:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: _selectedAutoSyncInterval,
                    isDense: true,
                    borderRadius: BorderRadius.circular(10),
                    items: const [
                      DropdownMenuItem(
                          value: '5 Detik', child: Text('5 Detik (Cepat)')),
                      DropdownMenuItem(
                          value: '15 Detik', child: Text('15 Detik (Ideal)')),
                      DropdownMenuItem(
                          value: '30 Detik', child: Text('30 Detik')),
                      DropdownMenuItem(
                          value: 'Manual', child: Text('Hanya Manual')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedAutoSyncInterval = val);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Interval sinkronisasi diatur ke $val'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Resolusi Konflik:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: _selectedConflictPolicy,
                    isDense: true,
                    borderRadius: BorderRadius.circular(10),
                    items: const [
                      DropdownMenuItem(
                          value: 'Data Terbaru Menang',
                          child: Text('Data Terbaru Menang (Timestamp)')),
                      DropdownMenuItem(
                          value: 'Master Server Menang',
                          child: Text('Master Server Menang (Otoritatif)')),
                      DropdownMenuItem(
                          value: 'Konfirmasi Manual',
                          child: Text('Tanya Operator (Manual)')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedConflictPolicy = val);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Aturan resolusi: $val'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSyncItemPill({
    required IconData icon,
    required Color color,
    required String title,
    required String status,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withAlpha(12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(45)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: color.withAlpha(220),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 3. DISCOVERED PEERS SECTION
  // ==========================================
  Widget _buildDiscoveredPeersSection(bool isCompact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Terminal Terhubung di WiFi Lokal',
          subtitle: 'Sinkronisasi peer-to-peer tanpa kabel & tanpa internet',
          icon: Icons.devices_other_rounded,
          action: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: LanDeviceDiscovery.instance.scanningNotifier,
                builder: (context, scanning, _) {
                  return OutlinedButton.icon(
                    onPressed: scanning
                        ? null
                        : () => LanDeviceDiscovery.instance.triggerManualScan(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brand,
                      side: const BorderSide(color: AppColors.brand),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    icon: RotationTransition(
                      turns: _radarCtrl,
                      child: const Icon(Icons.radar_rounded, size: 17),
                    ),
                    label: Text(scanning ? 'Memindai...' : 'Pindai WiFi'),
                  );
                },
              ),
              OutlinedButton.icon(
                onPressed: () => _showManualConnectDialog(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F4C81),
                  side: const BorderSide(color: Color(0xFF0F4C81)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.add_link_rounded, size: 17),
                label: const Text('Hubungkan IP'),
              ),
              TextButton.icon(
                onPressed: () {
                  LanDeviceDiscovery.instance.addDemoPeers();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          '3 Terminal Demo (KDS Dapur, Kasir 2, Tablet Waiter) berhasil ditambahkan!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.group_add_rounded, size: 16),
                label: const Text('Simulasi 3 Peer'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder<List<LanPeerDevice>>(
          valueListenable: LanDeviceDiscovery.instance.peersNotifier,
          builder: (context, peers, _) {
            if (peers.isEmpty) {
              return HoverCard(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.brand.withAlpha(16),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.wifi_find_rounded,
                            size: 44, color: AppColors.brand),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Belum Ada Terminal Lain yang Terdeteksi',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Buka aplikasi Supernova POS di HP/Tablet kasir atau layar dapur lain pada WiFi yang sama,\natau tekan tombol "Simulasi 3 Peer" di atas untuk mencoba transfer data dan pesanan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () =>
                                LanDeviceDiscovery.instance.addDemoPeers(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brand,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.play_arrow_rounded, size: 18),
                            label: const Text('Coba Simulasi 3 Peer Sekarang'),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () => _showManualConnectDialog(context),
                            icon: const Icon(Icons.settings_ethernet_rounded,
                                size: 18),
                            label: const Text('Ketik IP Target'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: peers.map((p) => _buildPeerCard(p, isCompact)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPeerCard(LanPeerDevice peer, bool isCompact) {
    final isKds = peer.role.toLowerCase().contains('kitchen') ||
        peer.role.toLowerCase().contains('dapur');
    final isWaiter = peer.role.toLowerCase().contains('waiter');

    final Color primaryColor = isKds
        ? const Color(0xFFF97316)
        : (isWaiter ? const Color(0xFFEC4899) : const Color(0xFF2563EB));

    final IconData deviceIcon = isKds
        ? Icons.soup_kitchen_rounded
        : (isWaiter ? Icons.tablet_mac_rounded : Icons.point_of_sale_rounded);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: HoverCard(
        padding: EdgeInsets.all(isCompact ? 14 : 18),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryColor, primaryColor.withAlpha(180)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withAlpha(60),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(deviceIcon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              peer.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withAlpha(25),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: const Color(0xFF10B981).withAlpha(80)),
                            ),
                            child: Text(
                              peer.latencyMs > 0
                                  ? 'ONLINE (${peer.latencyMs} ms)'
                                  : 'ONLINE',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF059669),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${peer.role} • ${peer.endpoint}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                          fontFamily: 'Courier',
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus / Putuskan Perangkat',
                  icon: const Icon(Icons.close_rounded,
                      size: 18, color: AppColors.muted),
                  onPressed: () {
                    LanDeviceDiscovery.instance.removePeer(peer.nodeId);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${peer.name} diputuskan dari daftar.'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            // Actions Row
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _pingDevice(peer),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF059669),
                    side: const BorderSide(color: Color(0xFF059669)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                  ),
                  icon: const Icon(Icons.network_ping_rounded, size: 15),
                  label: const Text('Ping Latensi', style: TextStyle(fontSize: 12)),
                ),
                if (isKds)
                  ElevatedButton.icon(
                    onPressed: () => _sendTestKitchenOrder(peer),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF97316),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 15),
                    label: const Text('Kirim Pesanan Dapur',
                        style: TextStyle(fontSize: 12)),
                  )
                else ...[
                  OutlinedButton.icon(
                    onPressed: () => _pushCatalog(peer),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brand,
                      side: const BorderSide(color: AppColors.brand),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    icon: const Icon(Icons.upload_rounded, size: 15),
                    label: const Text('Kirim Katalog',
                        style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _pullCatalog(peer),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brand,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 15),
                    label: const Text('Tarik Katalog',
                        style: TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 4. BROADCAST NOTIFICATION SECTION
  // ==========================================
  Widget _buildBroadcastSection(bool isCompact) {
    return HoverCard(
      padding: EdgeInsets.all(isCompact ? 16 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Kirim Pesan Notifikasi Antar-Terminal',
            subtitle: 'Broadcast teks langsung ke seluruh layar kasir dan dapur',
            icon: Icons.campaign_rounded,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _broadcastCtrl,
                  decoration: InputDecoration(
                    hintText: 'Ketik pengumuman atau instruksi ke seluruh terminal...',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onSubmitted: (val) => _sendBroadcast(),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: _sendBroadcast,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F4C81),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 13),
                ),
                icon: const Icon(Icons.send_rounded, size: 16),
                label: const Text('Kirim'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              const Text('Templat cepat:',
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
              ActionChip(
                label: const Text('🛎️ Pesanan #104 Siap Disajikan',
                    style: TextStyle(fontSize: 11)),
                onPressed: () {
                  _broadcastCtrl.text = 'Pesanan #104 Siap Disajikan';
                  _sendBroadcast();
                },
              ),
              ActionChip(
                label: const Text('⏳ Dapur Sedang Ramai (+10 mnt)',
                    style: TextStyle(fontSize: 11)),
                onPressed: () {
                  _broadcastCtrl.text = 'Dapur sedang ramai, estimasi +10 menit';
                  _sendBroadcast();
                },
              ),
              ActionChip(
                label: const Text('📦 Stok Beras Menipis',
                    style: TextStyle(fontSize: 11)),
                onPressed: () {
                  _broadcastCtrl.text = 'Peringatan: Stok Beras Menipis';
                  _sendBroadcast();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _sendBroadcast() {
    final text = _broadcastCtrl.text.trim();
    if (text.isEmpty) return;
    SyncManager.instance.broadcastNotice(text);
    _broadcastCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Notifikasi berhasil dibroadcast: "$text"'),
        backgroundColor: const Color(0xFF0F4C81),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ==========================================
  // 5. LIVE AUDIT LOGS SECTION
  // ==========================================
  Widget _buildLiveAuditLogsSection(bool isCompact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Live WebSocket Packet Stream & Audit Terminal',
          subtitle: 'Log transaksi, ping UDP, dan sinkronisasi data antar-perangkat',
          icon: Icons.terminal_rounded,
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Bersihkan Log',
                icon: const Icon(Icons.delete_sweep_rounded, size: 20),
                onPressed: () {
                  LanSyncHub.instance.logsNotifier.value = [];
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Log audit terminal dibersihkan.'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Salin Seluruh Log',
                icon: const Icon(Icons.copy_all_rounded, size: 20),
                onPressed: () {
                  final logs = LanSyncHub.instance.logsNotifier.value.join('\n');
                  Clipboard.setData(ClipboardData(text: logs));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Seluruh log disalin ke clipboard!'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 220,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF1E293B), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(40),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ValueListenableBuilder<List<String>>(
            valueListenable: LanSyncHub.instance.logsNotifier,
            builder: (context, logs, _) {
              if (logs.isEmpty) {
                return const Center(
                  child: Text(
                    'Menunggu transmisi paket data jaringan WiFi lokal...',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                  ),
                );
              }
              return ListView.builder(
                itemCount: logs.length,
                itemBuilder: (context, i) {
                  final log = logs[i];
                  Color textColor = const Color(0xFFE2E8F0);
                  if (log.contains('❌') || log.contains('Gagal')) {
                    textColor = const Color(0xFFF87171);
                  } else if (log.contains('⚡') || log.contains('aktif') || log.contains('Berhasil')) {
                    textColor = const Color(0xFF34D399);
                  } else if (log.contains('🛎️') || log.contains('Pesanan')) {
                    textColor = const Color(0xFFFBBF24);
                  } else if (log.contains('🔗') || log.contains('WebSocket')) {
                    textColor = const Color(0xFF60A5FA);
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: Text(
                      log,
                      style: TextStyle(
                        fontFamily: 'Courier',
                        fontSize: 11.5,
                        color: textColor,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // ACTION HANDLERS
  // ==========================================
  Future<void> _bulkSyncAll(BuildContext context) async {
    final res = await SyncManager.instance.bulkSyncAllPeers();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message),
        backgroundColor: res.success ? AppColors.success : AppColors.danger,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _pingDevice(LanPeerDevice peer) async {
    final latency = await SyncManager.instance.pingPeer(peer);
    if (!mounted) return;
    if (latency != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('⚡ Ping ke ${peer.name} berhasil: $latency ms (Koneksi Stabil)'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Gagal ping ke ${peer.name} (${peer.endpoint})'),
          backgroundColor: AppColors.danger,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _pushCatalog(LanPeerDevice peer) async {
    final res = await SyncManager.instance.pushCatalogToPeer(peer);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message),
        backgroundColor: res.success ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Future<void> _pullCatalog(LanPeerDevice peer) async {
    final res = await SyncManager.instance.pullCatalogFromPeer(peer);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message),
        backgroundColor: res.success ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Future<void> _sendTestKitchenOrder(LanPeerDevice peer) async {
    final res = await SyncManager.instance.sendTestOrderToKitchen(peer);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message),
        backgroundColor: res.success ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Future<void> _testBackendConnection(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 18),
                Text('Menguji koneksi server lokal...'),
              ],
            ),
          ),
        ),
      ),
    );

    final result = await SyncManager.instance.testBackendConnection();
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    final isOk = result['connected'] == true;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isOk ? Icons.check_circle_rounded : Icons.error_rounded,
              color: isOk ? AppColors.success : AppColors.danger,
            ),
            const SizedBox(width: 8),
            Text(isOk ? 'Koneksi Backend Berhasil!' : 'Koneksi Terkendala'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isOk
                  ? 'Server Rust/LAN Axum aktif dan merespons dengan sukses di dalam aplikasi.'
                  : 'Gagal menghubungi server lokal: ${result['error']}',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            if (isOk) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Endpoint: ${result['endpoint']}\nPayload: ${result['data']}',
                  style: const TextStyle(
                      fontFamily: 'Courier', fontSize: 11.5),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showManualConnectDialog(BuildContext context) {
    final ipCtrl = TextEditingController(text: '192.168.1.');
    final portCtrl = TextEditingController(text: '8080');
    final nameCtrl = TextEditingController(text: 'Terminal Kasir Tambahan');
    String selectedRole = 'Terminal Kasir Cabang';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.add_link_rounded, color: AppColors.brand),
              SizedBox(width: 8),
              Text('Hubungkan Perangkat Manual'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Masukkan alamat IP dan port perangkat di jaringan WiFi yang sama:',
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Perangkat',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: ipCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Alamat IP (e.g. 192.168.1.50)',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: portCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Port',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Peran Perangkat',
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'Terminal Kasir Cabang',
                        child: Text('Kasir Tambahan (POS 2)')),
                    DropdownMenuItem(
                        value: 'Kitchen Display (Dapur)',
                        child: Text('Layar Dapur (KDS)')),
                    DropdownMenuItem(
                        value: 'Waiter Mobile POS',
                        child: Text('Tablet Waiter Order')),
                  ],
                  onChanged: (val) {
                    if (val != null) setDlgState(() => selectedRole = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final ip = ipCtrl.text.trim();
                final port = int.tryParse(portCtrl.text.trim()) ?? 8080;
                final name = nameCtrl.text.trim().isEmpty
                    ? 'Terminal $ip'
                    : nameCtrl.text.trim();

                LanDeviceDiscovery.instance.addManualDevice(
                  name: name,
                  ip: ip,
                  port: port,
                  role: selectedRole,
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$name ($ip:$port) berhasil ditambahkan!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('Hubungkan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangeRoleDialog(BuildContext context) {
    final currentRole = StoreSettingsController.instance.value.nodeRole;
    String selectedRole = currentRole;

    final roles = [
      {
        'role': 'Master Server (POS Utama)',
        'subtitle': 'Pusat data, katalog utama & gateway lokal',
        'icon': Icons.admin_panel_settings_rounded,
        'color': const Color(0xFF10B981),
      },
      {
        'role': 'Terminal Kasir Cabang',
        'subtitle': 'Kasir tambahan yang menyinkronkan data ke Master',
        'icon': Icons.point_of_sale_rounded,
        'color': const Color(0xFF2563EB),
      },
      {
        'role': 'Kitchen Display (Dapur)',
        'subtitle': 'Layar penerima antrean pesanan dapur (KDS)',
        'icon': Icons.soup_kitchen_rounded,
        'color': const Color(0xFFF97316),
      },
      {
        'role': 'Waiter Order Tablet',
        'subtitle': 'Tablet pelayan untuk pencatatan di meja makan',
        'icon': Icons.tablet_mac_rounded,
        'color': const Color(0xFFEC4899),
      },
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.badge_rounded, color: AppColors.brand),
              SizedBox(width: 8),
              Text('Ganti Peran Node Terminal'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: roles.map((r) {
                final roleName = r['role'] as String;
                final subtitle = r['subtitle'] as String;
                final icon = r['icon'] as IconData;
                final color = r['color'] as Color;
                final isSelected = selectedRole == roleName;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => setDlgState(() => selectedRole = roleName),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? color.withAlpha(20) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? color : AppColors.line,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: color.withAlpha(30),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: color, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  roleName,
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                    fontSize: 13.5,
                                    color: isSelected ? color : AppColors.ink,
                                  ),
                                ),
                                Text(
                                  subtitle,
                                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(Icons.check_circle_rounded, color: color, size: 20),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                StoreSettingsController.instance.updateSettings(
                  (s) => s.copyWith(nodeRole: selectedRole),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Peran node diubah menjadi: $selectedRole'),
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPairingDialog(BuildContext context) {
    final settings = StoreSettingsController.instance.value;
    final hub = LanSyncHub.instance;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.qr_code_2_rounded, color: AppColors.brand),
            SizedBox(width: 8),
            Text('Pairing Perangkat Baru'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gunakan HP/Tablet lain untuk memindai kode atau masukkan PIN pairing:',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line, width: 2),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.qr_code_rounded,
                              size: 80, color: Colors.grey.shade800),
                          const SizedBox(height: 4),
                          const Text(
                            'SCAN VIA APP',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      settings.storeName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'PIN PAIRING: 8899',
                      style: TextStyle(
                        fontFamily: 'Courier',
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.brand,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'URL Server: ${hub.serverUrl}',
              style: const TextStyle(
                fontFamily: 'Courier',
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
