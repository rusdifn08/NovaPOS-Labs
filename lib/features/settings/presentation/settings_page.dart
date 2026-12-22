import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../../core/config/store_settings.dart';
import '../../../core/backend/lan_sync_hub.dart';
import '../../../core/backend/sync_manager.dart';
import '../../dashboard/presentation/app_shell.dart' show PageFrame;

/// PRD Modul 1/7 & Pengaturan Sistem Lengkap:
/// Ubah Nama Toko, Karyawan, Pajak, Struk, Hardware, dan Rust Backend Sync.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  late final TextEditingController _storeNameCtrl;
  late final TextEditingController _taglineCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _headerCtrl;
  late final TextEditingController _footerCtrl;
  late final TextEditingController _cashierNameCtrl;
  late final TextEditingController _cashierRoleCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 5, vsync: this);
    final s = StoreSettingsController.instance.value;
    _storeNameCtrl = TextEditingController(text: s.storeName);
    _taglineCtrl = TextEditingController(text: s.tagline);
    _addressCtrl = TextEditingController(text: s.address);
    _phoneCtrl = TextEditingController(text: s.phone);
    _headerCtrl = TextEditingController(text: s.receiptHeader);
    _footerCtrl = TextEditingController(text: s.receiptFooter);
    _cashierNameCtrl = TextEditingController(text: s.cashierName);
    _cashierRoleCtrl = TextEditingController(text: s.cashierRole);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _storeNameCtrl.dispose();
    _taglineCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _headerCtrl.dispose();
    _footerCtrl.dispose();
    _cashierNameCtrl.dispose();
    _cashierRoleCtrl.dispose();
    super.dispose();
  }

  void _saveStoreProfile() {
    StoreSettingsController.instance.updateSettings((cur) => cur.copyWith(
          storeName: _storeNameCtrl.text.trim(),
          tagline: _taglineCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          receiptHeader: _headerCtrl.text.trim(),
          receiptFooter: _footerCtrl.text.trim(),
        ));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Identitas & Nama Toko berhasil diperbarui!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _saveCashierProfile() {
    StoreSettingsController.instance.updateSettings((cur) => cur.copyWith(
          cashierName: _cashierNameCtrl.text.trim(),
          cashierRole: _cashierRoleCtrl.text.trim(),
        ));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Data Karyawan & Jabatan berhasil disimpan!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: 'Pengaturan Sistem',
      subtitle: 'Kustomisasi identitas toko, karyawan, pajak, struk & engine Rust',
      icon: Icons.tune_rounded,
      accent: AppColors.brand,
      child: Column(
        children: [
          // Sub-Tab Navigation Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: TabBar(
              controller: _tabCtrl,
              isScrollable: true,
              labelColor: AppColors.brand,
              unselectedLabelColor: AppColors.muted,
              indicatorColor: AppColors.brand,
              indicatorWeight: 3,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(icon: Icon(Icons.storefront_rounded, size: 18), text: 'Identitas Toko'),
                Tab(icon: Icon(Icons.badge_rounded, size: 18), text: 'Karyawan & Akses'),
                Tab(icon: Icon(Icons.percent_rounded, size: 18), text: 'Pajak & Biaya'),
                Tab(icon: Icon(Icons.receipt_long_rounded, size: 18), text: 'Struk & Hardware'),
                Tab(icon: Icon(Icons.wifi_tethering_rounded, size: 18), text: 'Rust Backend & Sync'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildStoreProfileTab(),
                _buildCashierTab(),
                _buildTaxesTab(),
                _buildReceiptTab(),
                _buildBackendTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 1. Tab Identitas Toko
  Widget _buildStoreProfileTab() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        HoverCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.store_rounded, color: AppColors.brand),
                  SizedBox(width: 10),
                  Text(
                    'Ubah Nama Toko & Informasi Bisnis',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Nama ini akan langsung tampil di sidebar, struk belanja kasir, dan laporan keuangan.',
                style: TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _storeNameCtrl,
                decoration: InputDecoration(
                  labelText: 'Nama Toko / Usaha *',
                  hintText: 'Contoh: Supernova Mart & Resto',
                  prefixIcon: const Icon(Icons.business_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _taglineCtrl,
                decoration: InputDecoration(
                  labelText: 'Slogan / Motto Usaha',
                  hintText: 'Contoh: Belanja Hemat, Murah & Berkualitas',
                  prefixIcon: const Icon(Icons.auto_awesome_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _addressCtrl,
                      decoration: InputDecoration(
                        labelText: 'Alamat Lengkap Toko',
                        hintText: 'Jl. Raya...',
                        prefixIcon: const Icon(Icons.location_on_rounded),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _phoneCtrl,
                      decoration: InputDecoration(
                        labelText: 'No. Telp / WhatsApp',
                        hintText: '0812-xxxx-xxxx',
                        prefixIcon: const Icon(Icons.phone_rounded),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: _saveStoreProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brand,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.save_rounded, size: 18),
                  label: const Text('Simpan Profil Toko', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 2. Tab Karyawan & Akses Kasir
  Widget _buildCashierTab() {
    return ValueListenableBuilder<StoreSettings>(
      valueListenable: StoreSettingsController.instance,
      builder: (context, settings, _) {
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            HoverCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.badge_rounded, color: AppColors.trust),
                      SizedBox(width: 10),
                      Text(
                        'Profil Karyawan & Kasir Aktif',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Informasi ini akan tertera pada kartu profil di bagian bawah sidebar serta struk kasir.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cashierNameCtrl,
                          decoration: InputDecoration(
                            labelText: 'Nama Karyawan *',
                            hintText: 'Contoh: Andi Pratama',
                            prefixIcon: const Icon(Icons.person_rounded),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _cashierRoleCtrl,
                          decoration: InputDecoration(
                            labelText: 'Jabatan / Peran *',
                            hintText: 'Contoh: Head Cashier & Supervisor',
                            prefixIcon: const Icon(Icons.work_rounded),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: settings.cashierShift,
                    decoration: InputDecoration(
                      labelText: 'Shift Kerja Aktif',
                      prefixIcon: const Icon(Icons.schedule_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Shift 1 (Pagi)', child: Text('Shift 1 (07:00 - 15:00)')),
                      DropdownMenuItem(value: 'Shift 2 (Siang)', child: Text('Shift 2 (15:00 - 23:00)')),
                      DropdownMenuItem(value: 'Shift 3 (Malam)', child: Text('Shift 3 (23:00 - 07:00)')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        StoreSettingsController.instance
                            .updateSettings((cur) => cur.copyWith(cashierShift: v));
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _saveCashierProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.trust,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.check_circle_rounded, size: 18),
                      label: const Text('Simpan Data Karyawan', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // 3. Tab Pajak & Biaya
  Widget _buildTaxesTab() {
    return ValueListenableBuilder<StoreSettings>(
      valueListenable: StoreSettingsController.instance,
      builder: (context, settings, _) {
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _SettingToggleTile(
              icon: Icons.percent_rounded,
              title: 'PPN 11% (Pajak Pertambahan Nilai)',
              subtitle: 'Diterapkan otomatis pada kalkulasi belanja di mesin kasir',
              value: settings.enableTax,
              onChanged: (v) => StoreSettingsController.instance
                  .updateSettings((cur) => cur.copyWith(enableTax: v)),
            ),
            _SettingToggleTile(
              icon: Icons.restaurant_rounded,
              title: 'PB1 10% (Pajak Restoran)',
              subtitle: 'Khusus mode F&B Dine-In untuk makanan & minuman olahan',
              value: settings.enableServiceCharge,
              onChanged: (v) => StoreSettingsController.instance
                  .updateSettings((cur) => cur.copyWith(enableServiceCharge: v)),
            ),
            _SettingToggleTile(
              icon: Icons.lock_rounded,
              title: 'Wajibkan PIN Manajer untuk Void',
              subtitle: 'Setiap pembatalan transaksi wajib verifikasi otorisasi',
              value: settings.voidPinRequired,
              onChanged: (v) => StoreSettingsController.instance
                  .updateSettings((cur) => cur.copyWith(voidPinRequired: v)),
            ),
            _SettingToggleTile(
              icon: Icons.volume_up_rounded,
              title: 'Efek Suara Beep saat Scan & Bayar',
              subtitle: 'Memberikan umpan balik suara instan saat barang terbaca',
              value: settings.soundEffects,
              onChanged: (v) => StoreSettingsController.instance
                  .updateSettings((cur) => cur.copyWith(soundEffects: v)),
            ),
          ],
        );
      },
    );
  }

  // 4. Tab Struk & Hardware
  Widget _buildReceiptTab() {
    return ValueListenableBuilder<StoreSettings>(
      valueListenable: StoreSettingsController.instance,
      builder: (context, settings, _) {
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            HoverCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Format Header & Footer Struk Belanja',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _headerCtrl,
                    decoration: InputDecoration(
                      labelText: 'Pesan Header Struk (Atas)',
                      hintText: 'Contoh: Selamat Datang di Supernova Mart!',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _footerCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Pesan Footer Struk (Bawah)',
                      hintText: 'Contoh: Terima kasih atas kunjungan Anda...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: settings.paperSize,
                    decoration: InputDecoration(
                      labelText: 'Lebar Kertas Thermal',
                      prefixIcon: const Icon(Icons.print_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: const [
                      DropdownMenuItem(value: '58mm', child: Text('58 mm (Printer Mobile Portabel / Bluetooth)')),
                      DropdownMenuItem(value: '80mm', child: Text('80 mm (Printer Desktop USB / LAN Kasir)')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        StoreSettingsController.instance
                            .updateSettings((cur) => cur.copyWith(paperSize: v));
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _saveStoreProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brand,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.save_rounded, size: 16),
                      label: const Text('Simpan Format Struk'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // 5. Tab Rust Backend & Sync
  Widget _buildBackendTab() {
    return ValueListenableBuilder<StoreSettings>(
      valueListenable: StoreSettingsController.instance,
      builder: (context, settings, _) {
        final hub = LanSyncHub.instance;
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            HoverCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withAlpha(30),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.wifi_tethering_rounded,
                            color: Color(0xFF6366F1)),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Rust Axum & LAN Sync Engine',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          Text('Sistem Backend 100% Offline via WiFi Lokal',
                              style: TextStyle(
                                  fontSize: 12, color: AppColors.muted)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: settings.nodeRole,
                    decoration: InputDecoration(
                      labelText: 'Peran Perangkat Ini di Jaringan WiFi',
                      prefixIcon: const Icon(Icons.hub_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Master Server (POS Utama)',
                        child: Text('Master Server (POS Utama — Menyimpan Data Induk)'),
                      ),
                      DropdownMenuItem(
                        value: 'Terminal Kasir Cabang',
                        child: Text('Terminal Kasir 2 / Kasir Cabang (Client)'),
                      ),
                      DropdownMenuItem(
                        value: 'Kitchen Display (KDS)',
                        child: Text('Kitchen Display / Layar Dapur (Monitor Pesanan)'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        StoreSettingsController.instance
                            .updateSettings((cur) => cur.copyWith(nodeRole: v));
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('STATUS SERVER LOKAL:',
                            style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        SelectableText(
                          'HTTP & WebSocket: ${hub.serverUrl}\nUDP Auto-Discovery Beacon: Port ${settings.discoveryPort}',
                          style: const TextStyle(
                            fontFamily: 'Courier',
                            color: Color(0xFF38BDF8),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final res =
                              await SyncManager.instance.testBackendConnection();
                          if (!context.mounted) return;
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Hasil Tes Koneksi Backend'),
                              content: Text(res['connected'] == true
                                  ? '✅ Server Backend Aktif dan Merespons Sehat!\n\nEngine: ${res['data']['engine']}\nTimestamp: ${res['data']['timestamp']}'
                                  : '❌ Gagal terhubung ke backend: ${res['error']}'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.bolt_rounded, size: 16),
                        label: const Text('Uji Kesehatan Backend'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SettingToggleTile extends StatelessWidget {
  const _SettingToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HoverCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.brand.withAlpha(14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.brand, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.brand,
            ),
          ],
        ),
      ),
    );
  }
}
