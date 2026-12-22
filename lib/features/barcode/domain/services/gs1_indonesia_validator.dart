/// Validasi dan Utilitas Standar GS1 Barcode Retail Indonesia (EAN-13, EAN-8, UPC).
class Gs1IndonesiaValidator {
  const Gs1IndonesiaValidator._();

  /// Prefix GS1 resmi untuk Indonesia adalah 899.
  static const String indonesiaPrefix = '899';

  /// Cek apakah barcode memiliki prefix GS1 Indonesia (899).
  static bool isIndonesianPrefix(String barcode) {
    final clean = barcode.replaceAll(RegExp(r'[^0-9]'), '');
    return clean.startsWith(indonesiaPrefix);
  }

  /// Cek apakah format EAN-13 valid dengan Modulo 10 Check Digit.
  static bool isValidEan13(String barcode) {
    final clean = barcode.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length != 13) return false;

    int sum = 0;
    for (int i = 0; i < 12; i++) {
      final digit = int.parse(clean[i]);
      // Bobot genap (indeks ganjil 1, 3, 5...) dikali 3, bobot ganjil dikali 1
      sum += (i % 2 == 1) ? digit * 3 : digit;
    }

    final calculatedCheck = (10 - (sum % 10)) % 10;
    final actualCheck = int.parse(clean[12]);

    return calculatedCheck == actualCheck;
  }

  /// Cek apakah format EAN-8 valid dengan Modulo 10 Check Digit.
  static bool isValidEan8(String barcode) {
    final clean = barcode.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length != 8) return false;

    int sum = 0;
    for (int i = 0; i < 7; i++) {
      final digit = int.parse(clean[i]);
      // Bobot ganjil (indeks genap 0, 2, 4, 6) dikali 3, genap dikali 1
      sum += (i % 2 == 0) ? digit * 3 : digit;
    }

    final calculatedCheck = (10 - (sum % 10)) % 10;
    final actualCheck = int.parse(clean[7]);

    return calculatedCheck == actualCheck;
  }

  /// Menghitung check digit EAN-13 dari 12 digit awal.
  static int computeEan13CheckDigit(String twelveDigits) {
    final clean = twelveDigits.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length < 12) return 0;

    int sum = 0;
    for (int i = 0; i < 12; i++) {
      final digit = int.parse(clean[i]);
      sum += (i % 2 == 1) ? digit * 3 : digit;
    }
    return (10 - (sum % 10)) % 10;
  }

  /// Format EAN-13 agar mudah dibaca kasir: "8 998866 200224"
  static String formatEan13(String barcode) {
    final clean = barcode.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length == 13) {
      return '${clean[0]} ${clean.substring(1, 7)} ${clean.substring(7, 13)}';
    }
    if (clean.length == 8) {
      return '${clean.substring(0, 4)} ${clean.substring(4, 8)}';
    }
    return barcode;
  }

  /// Deteksi asal negara prefix barcode internasional.
  static String getCountryPrefixDescription(String barcode) {
    final clean = barcode.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length < 3) return 'Format Pendek';

    final prefix3 = clean.substring(0, 3);
    final prefix2 = clean.substring(0, 2);
    final p3 = int.tryParse(prefix3) ?? -1;
    final p2 = int.tryParse(prefix2) ?? -1;

    if (prefix3 == '899') {
      return 'Indonesia (GS1 Prefix 899)';
    } else if (p3 >= 0 && p3 <= 139) {
      return 'Amerika Serikat & Kanada (UPC)';
    } else if (p3 >= 300 && p3 <= 379) {
      return 'Prancis (GS1)';
    } else if (p3 >= 400 && p3 <= 440) {
      return 'Jerman (GS1)';
    } else if (p3 >= 450 && p3 <= 459 || (p3 >= 490 && p3 <= 499)) {
      return 'Jepang (JAN)';
    } else if (p3 >= 500 && p3 <= 509) {
      return 'Inggris (GS1 UK)';
    } else if (p3 >= 690 && p3 <= 699) {
      return 'Tiongkok (GS1)';
    } else if (prefix3 == '880') {
      return 'Korea Selatan (GS1)';
    } else if (prefix3 == '885') {
      return 'Thailand (GS1)';
    } else if (prefix3 == '888') {
      return 'Singapura (GS1)';
    } else if (prefix3 == '955') {
      return 'Malaysia (GS1)';
    } else if (p3 >= 930 && p3 <= 939) {
      return 'Australia (GS1)';
    } else if (p2 >= 20 && p2 <= 29) {
      return 'Barcode Internal Toko / Timbangan';
    }

    return 'Internasional (GS1 Global)';
  }
}
