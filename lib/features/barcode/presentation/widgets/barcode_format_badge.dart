import 'package:flutter/material.dart';
import '../../domain/models/barcode_scan_result.dart';

/// Badge representasi status validitas standar GS1 Indonesia & format barcode.
class BarcodeFormatBadge extends StatelessWidget {
  const BarcodeFormatBadge({
    required this.scanResult,
    this.compact = false,
    super.key,
  });

  final BarcodeScanResult scanResult;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isIndo = scanResult.isIndonesianGs1;
    final isValid = scanResult.isValidGs1;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 8,
      ),
      decoration: BoxDecoration(
        color: isIndo
            ? const Color(0xFF064E3B) // Dark Emerald
            : const Color(0xFF1E293B), // Slate 800
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isIndo
              ? const Color(0xFF10B981) // Emerald border
              : const Color(0xFF475569),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Flag / Indicator
          if (isIndo) ...[
            Container(
              width: 16,
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Colors.white24, width: 0.5),
              ),
              child: Column(
                children: [
                  Expanded(child: Container(color: const Color(0xFFEF4444))),
                  Expanded(child: Container(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(width: 6),
          ] else ...[
            Icon(
              Icons.qr_code_2_rounded,
              color: isValid ? const Color(0xFF38BDF8) : const Color(0xFF94A3B8),
              size: 14,
            ),
            const SizedBox(width: 6),
          ],

          // Label
          Text(
            scanResult.formatLabel,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: isIndo ? const Color(0xFF6EE7B7) : Colors.white,
            ),
          ),

          if (isValid) ...[
            const SizedBox(width: 6),
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF34D399),
              size: 13,
            ),
          ],
        ],
      ),
    );
  }
}
