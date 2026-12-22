import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';

/// Hasil analisis spektrum visual dan profil warna kemasan produk ritel Indonesia
class PackagingColorProfile {
  const PackagingColorProfile({
    required this.greenRatio,
    required this.redRatio,
    required this.yellowRatio,
    required this.warmRatio,
    required this.blueRatio,
    required this.whiteRatio,
    required this.darkRatio,
    required this.avgR,
    required this.avgG,
    required this.avgB,
    required this.totalPixels,
    required this.topHalfRed,
    required this.middleWarm,
    required this.hasDistinctProduct,
  });

  final double greenRatio;
  final double redRatio;
  final double yellowRatio;
  final double warmRatio;
  final double blueRatio;
  final double whiteRatio;
  final double darkRatio;
  final double avgR;
  final double avgG;
  final double avgB;
  final int totalPixels;
  final bool topHalfRed;
  final bool middleWarm;
  final bool hasDistinctProduct;

  @override
  String toString() =>
      'ColorProfile(R: ${(redRatio * 100).toStringAsFixed(1)}%, '
      'G: ${(greenRatio * 100).toStringAsFixed(1)}%, '
      'Y: ${(yellowRatio * 100).toStringAsFixed(1)}%, '
      'Warm: ${(warmRatio * 100).toStringAsFixed(1)}%, '
      'B: ${(blueRatio * 100).toStringAsFixed(1)}%, '
      'W: ${(whiteRatio * 100).toStringAsFixed(1)}%, '
      'AvgRGB: (${avgR.toStringAsFixed(0)}, ${avgG.toStringAsFixed(0)}, ${avgB.toStringAsFixed(0)}), '
      'Distinct: $hasDistinctProduct)';
}

/// Analyzer warna dan fitur visual piksel kemasan asli (uncompressed raw RGBA)
class ImageColorAnalyzer {
  ImageColorAnalyzer._();
  static final ImageColorAnalyzer instance = ImageColorAnalyzer._();

  /// Dekode citra JPEG/PNG ke RGBA 64x64 dan hitung profil warna sesungguhnya
  Future<PackagingColorProfile?> analyzeDecodedPixels(Uint8List imageBytes) async {
    try {
      final codec = await ui.instantiateImageCodec(
        imageBytes,
        targetWidth: 64,
        targetHeight: 64,
      );
      final frameInfo = await codec.getNextFrame();
      final image = frameInfo.image;
      final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);

      if (byteData == null) return null;

      final pixels = byteData.buffer.asUint8List();
      return analyzeRawRgbaBuffer(pixels, 64, 64);
    } catch (e) {
      debugPrint('[ImageColorAnalyzer] Error decoding image pixels: $e');
      return null;
    }
  }

  /// Menganalisis buffer raw RGBA (bisa dari decoded image atau Web Canvas)
  PackagingColorProfile analyzeRawRgbaBuffer(Uint8List rgba, int width, int height) {
    int greenCount = 0;
    int redCount = 0;
    int yellowCount = 0;
    int warmCount = 0;
    int blueCount = 0;
    int whiteCount = 0;
    int darkCount = 0;
    int total = 0;

    double sumR = 0;
    double sumG = 0;
    double sumB = 0;

    int topRedCount = 0;
    int topTotal = 0;
    int midWarmCount = 0;
    int midTotal = 0;

    final halfH = height ~/ 2;
    final quarterH = height ~/ 4;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final idx = (y * width + x) * 4;
        if (idx + 3 >= rgba.length) break;

        final r = rgba[idx];
        final g = rgba[idx + 1];
        final b = rgba[idx + 2];
        final a = rgba[idx + 3];

        if (a < 50) continue; // Abaikan piksel transparan

        total++;
        sumR += r;
        sumG += g;
        sumB += b;

        // Cek White & Dark
        if (r > 180 && g > 180 && b > 180) {
          whiteCount++;
        } else if (r < 50 && g < 50 && b < 50) {
          darkCount++;
        }

        // Cek Red (logo Indomie / teks Ayam Bawang / Sampoerna)
        if (r > 110 && r > g * 1.15 && r > b * 1.15) {
          redCount++;
          if (y < halfH) {
            topRedCount++;
          }
        }
        // Cek Green (kemasan Soto Mie / daun bawang)
        else if (g > 70 && g > r * 1.15 && g > b * 1.15) {
          greenCount++;
        }
        // Cek Golden Yellow (mie instan / kuah kuning)
        else if (r > 120 && g > 105 && b < 100) {
          yellowCount++;
        }
        // Cek Warm Tone (kuah ayam bawang, kuning telur, minyak bawang)
        else if (r > 120 && g > 75 && b < 95) {
          warmCount++;
          if (y >= quarterH && y <= halfH + quarterH) {
            midWarmCount++;
          }
        }
        // Cek Blue (Aqua / Pocari)
        else if (b > 100 && b > r * 1.20 && b > g * 1.05) {
          blueCount++;
        }

        if (y < halfH) topTotal++;
        if (y >= quarterH && y <= halfH + quarterH) midTotal++;
      }
    }

    final safeTotal = math.max(1, total).toDouble();
    final redRatio = redCount / safeTotal;
    final greenRatio = greenCount / safeTotal;
    final yellowRatio = yellowCount / safeTotal;
    final warmRatio = warmCount / safeTotal;
    final blueRatio = blueCount / safeTotal;
    final whiteRatio = whiteCount / safeTotal;
    final darkRatio = darkCount / safeTotal;

    final avgR = total > 0 ? (sumR / total) : 0.0;
    final avgG = total > 0 ? (sumG / total) : 0.0;
    final avgB = total > 0 ? (sumB / total) : 0.0;

    // Deteksi keberadaan kemasan produk ritel (bukan sekedar background kamar/ruangan polos)
    final hasDistinctProduct = redRatio > 0.12 ||
        blueRatio > 0.14 ||
        (yellowRatio > 0.10 && greenRatio > 0.05) ||
        (whiteRatio > 0.32 && redRatio > 0.03) ||
        (warmRatio > 0.08 && redRatio > 0.10);

    return PackagingColorProfile(
      greenRatio: greenRatio,
      redRatio: redRatio,
      yellowRatio: yellowRatio,
      warmRatio: warmRatio,
      blueRatio: blueRatio,
      whiteRatio: whiteRatio,
      darkRatio: darkRatio,
      avgR: avgR,
      avgG: avgG,
      avgB: avgB,
      totalPixels: total,
      topHalfRed: topTotal > 0 && (topRedCount / topTotal) > 0.10,
      middleWarm: midTotal > 0 && (midWarmCount / midTotal) > 0.08,
      hasDistinctProduct: hasDistinctProduct,
    );
  }

  /// Menentukan prediksi SKU produk Indonesia dari profil warna dan nama file.
  /// Mengembalikan `null` jika tidak ada kemasan produk yang terdeteksi (mencegah ghost detection).
  String? predictProductFromProfile({
    required PackagingColorProfile profile,
    String? fileName,
  }) {
    final nameLower = (fileName ?? '').toLowerCase();

    // 1. Prioritas Nama File jika ada kata kunci eksplisit
    if (nameLower.contains('ayam') || nameLower.contains('bawang') || nameLower.contains('abw')) {
      return 'Indomie Ayam Bawang';
    }
    if (nameLower.contains('goreng') || nameLower.contains('gor')) {
      return 'Indomie Mi Goreng Original';
    }
    if (nameLower.contains('soto') || nameLower.contains('sot')) {
      return 'Indomie Soto Mie';
    }
    if (nameLower.contains('kari') || nameLower.contains('kri')) {
      return 'Indomie Kari Ayam';
    }
    if (nameLower.contains('sampoerna') || nameLower.contains('mild')) {
      return 'Sampoerna A Mild 16';
    }
    if (nameLower.contains('surya') || nameLower.contains('gudang garam')) {
      return 'Gudang Garam Surya 16';
    }
    if (nameLower.contains('djarum')) {
      return 'Djarum Super 12';
    }
    if (nameLower.contains('chitato')) {
      return 'Chitato Sapi Panggang 68g';
    }
    if (nameLower.contains('aqua')) {
      return 'Aqua Botol 600ml';
    }
    if (nameLower.contains('pocari')) {
      return 'Pocari Sweat Botol 500ml';
    }
    if (nameLower.contains('ultra')) {
      return 'Ultra Milk Cokelat 250ml';
    }
    if (nameLower.contains('bimoli')) {
      return 'Minyak Goreng Bimoli 1L';
    }
    if (nameLower.contains('bango')) {
      return 'Bango Kecap Manis 520ml';
    }

    // 2. Analisis Spektrum Visual Citra Produk Ritel Indonesia Sesungguhnya:
    // A. Aqua / Pocari: Biru dominan tinggi (label botol minuman biru pekat)
    if (profile.blueRatio > 0.25 && profile.blueRatio > profile.redRatio * 2.0 && profile.whiteRatio < 0.25) {
      return 'Aqua Botol 600ml';
    }

    // B. Rokok Sampoerna A Mild: Putih bersih tinggi (>35%) dengan aksen merah geometri
    if (profile.whiteRatio > 0.35 && profile.redRatio > 0.04 && profile.yellowRatio < 0.08) {
      return 'Sampoerna A Mild 16';
    }

    // C. Kemasan Indomie Soto Mie: Hijau jeruk nipis + Kuning kuah soto
    if (profile.yellowRatio > 0.14 && profile.greenRatio > 0.06 && profile.blueRatio < 0.06) {
      return 'Indomie Soto Mie';
    }

    // D. Kemasan Indomie Ayam Bawang (Kemasan Fisik Asli):
    // Ciri khas: Huruf merah "Ayam Bawang" tebal & logo Indomie merah di atas (redRatio > 16%),
    // dipadukan dengan kuah ayam kuning/hangat, telur rebus, dan bumbu gurih (yellowRatio/warmRatio > 4%),
    // serta kandungan warna biru sangat minim (< 6%).
    if (profile.redRatio > 0.16 &&
        (profile.yellowRatio > 0.03 || profile.warmRatio > 0.04) &&
        profile.blueRatio < 0.08) {
      return 'Indomie Ayam Bawang';
    }

    // E. Kemasan Indomie Mi Goreng Original:
    // Kemasan dominan putih bersih dengan strip merah atas, piring mie cokelat goreng kering
    if (profile.whiteRatio > 0.22 && profile.redRatio > 0.12 && profile.yellowRatio < 0.07) {
      return 'Indomie Mi Goreng Original';
    }

    // F. Chitato Sapi Panggang: Kemasan cokelat gelap / gurih
    if (profile.darkRatio > 0.20 && (profile.redRatio > 0.10 || profile.yellowRatio > 0.10)) {
      return 'Chitato Sapi Panggang 68g';
    }

    // Jika tidak ada pola kemasan fisik yang cocok, jangan menebak sembarangan
    return null;
  }
}
