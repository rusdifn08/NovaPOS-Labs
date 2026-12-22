import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/gs1_indonesia_validator.dart';

/// Hasil pembacaan scan barcode retail berstandar GS1 Indonesia & Internasional.
class BarcodeScanResult {
  const BarcodeScanResult({
    required this.rawCode,
    required this.format,
    required this.timestamp,
    this.isValidGs1 = false,
    this.isIndonesianGs1 = false,
    this.countryOfOrigin = '',
  });

  final String rawCode;
  final BarcodeFormat format;
  final DateTime timestamp;
  final bool isValidGs1;
  final bool isIndonesianGs1;
  final String countryOfOrigin;

  /// Buat instance [BarcodeScanResult] dari raw barcode yang terbaca.
  factory BarcodeScanResult.fromRaw({
    required String rawCode,
    BarcodeFormat format = BarcodeFormat.ean13,
  }) {
    final cleanCode = rawCode.trim();
    final isIndo = Gs1IndonesiaValidator.isIndonesianPrefix(cleanCode);
    final isValid = Gs1IndonesiaValidator.isValidEan13(cleanCode) ||
        Gs1IndonesiaValidator.isValidEan8(cleanCode);
    final country = Gs1IndonesiaValidator.getCountryPrefixDescription(cleanCode);

    return BarcodeScanResult(
      rawCode: cleanCode,
      format: format,
      timestamp: DateTime.now(),
      isValidGs1: isValid,
      isIndonesianGs1: isIndo,
      countryOfOrigin: country,
    );
  }

  /// Format tampilan rapi, contoh: "8 998866 200224"
  String get formattedCode => Gs1IndonesiaValidator.formatEan13(rawCode);

  /// Nama format pembacaan
  String get formatLabel {
    switch (format) {
      case BarcodeFormat.ean13:
        return isIndonesianGs1 ? 'EAN-13 Indonesia (GS1 899)' : 'EAN-13 Retail';
      case BarcodeFormat.ean8:
        return 'EAN-8 Compact';
      case BarcodeFormat.upcA:
        return 'UPC-A Retail';
      case BarcodeFormat.upcE:
        return 'UPC-E Compact';
      case BarcodeFormat.code128:
        return 'Code 128 Logistik';
      case BarcodeFormat.code39:
        return 'Code 39 Standar';
      case BarcodeFormat.qrCode:
        return 'QR Code 2D';
      default:
        return 'Barcode 1D';
    }
  }

  @override
  String toString() =>
      'BarcodeScanResult(code: $rawCode, format: $formatLabel, valid: $isValidGs1)';
}
