import 'barcode_beep_stub.dart'
    if (dart.library.html) 'barcode_beep_web.dart';

/// Layanan efek suara optik laser scanner kasir supermarket profesional.
class BarcodeBeepService {
  const BarcodeBeepService._();

  /// Suara 'BEEP' laser kasir frekuensi tinggi (2200 Hz).
  static void playScanBeep() {
    playWebScannerBeep(frequency: 2200, durationMs: 75);
  }

  /// Suara konfirmasi sukses ganda untuk pendaftaran produk.
  static void playSuccessChime() {
    playWebScannerBeep(frequency: 1800, durationMs: 60);
    Future.delayed(const Duration(milliseconds: 100), () {
      playWebScannerBeep(frequency: 2400, durationMs: 90);
    });
  }

  /// Suara 'BUZZ' jika barcode tidak dikenal atau gagal dibaca.
  static void playErrorBeep() {
    playWebErrorBeep();
  }
}
