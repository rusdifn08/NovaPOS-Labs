import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pro_ui.dart';
import '../../dashboard/presentation/app_shell.dart' show PageFrame;

/// PRD Modul 6 — Hardware Integration Ecosystem (offline).
class HardwarePage extends StatelessWidget {
  const HardwarePage({super.key});

  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'Perangkat Keras',
        subtitle: 'Printer, laci kas, scanner & label',
        child: ListView(
          children: const [
            _DeviceTile(
              icon: Icons.print_rounded,
              title: 'Printer Kasir (Bluetooth)',
              detail: 'Struk pembayaran · status: terhubung',
              connected: true,
            ),
            _DeviceTile(
              icon: Icons.soup_kitchen_rounded,
              title: 'Printer Dapur (LAN)',
              detail: 'Tiket pesanan makanan · status: terhubung',
              connected: true,
            ),
            _DeviceTile(
              icon: Icons.local_bar_rounded,
              title: 'Printer Bar (Bluetooth)',
              detail: 'Tiket pesanan minuman · status: offline',
              connected: false,
            ),
            _DeviceTile(
              icon: Icons.point_of_sale_rounded,
              title: 'Laci Kas (RJ11)',
              detail: 'Trigger otomatis saat pembayaran tunai',
              connected: true,
            ),
            _DeviceTile(
              icon: Icons.qr_code_scanner_rounded,
              title: 'Barcode Scanner (USB)',
              detail: 'HID keyboard mode · plug & play',
              connected: true,
            ),
            _DeviceTile(
              icon: Icons.label_rounded,
              title: 'Label / Barcode Generator',
              detail: 'Cetak price tag & stiker barcode internal',
              connected: false,
            ),
          ],
        ),
      );
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.icon,
    required this.title,
    required this.detail,
    required this.connected,
  });
  final IconData icon;
  final String title;
  final String detail;
  final bool connected;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: HoverCard(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (connected ? AppColors.success : AppColors.muted)
                    .withAlpha(18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon,
                  color: connected ? AppColors.success : AppColors.muted,
                  size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 3),
                  Text(detail,
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            Icon(
              connected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: connected ? AppColors.success : AppColors.muted,
              size: 18,
            ),
          ]),
        ),
      );
}
