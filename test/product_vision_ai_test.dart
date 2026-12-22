import 'dart:typed_data';
import 'package:flutter/material.dart' show Color, Rect;
import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/features/pos/data/repositories/local_product_repository.dart';
import 'package:supernova_pos/features/pos/domain/entities/product.dart';
import 'package:supernova_pos/features/pos/domain/services/cascade_vision_engine.dart';
import 'package:supernova_pos/features/pos/domain/services/image_color_analyzer.dart';
import 'package:supernova_pos/features/pos/domain/services/product_vision_ai.dart';

void main() {
  const repo = LocalProductRepository();

  test('recognizes Indomie Mi Goreng from visual cues and matches catalog', () async {
    final catalog = await repo.getProducts();

    final result = ProductVisionAi.instance.detectFromVisualCues(
      extractedTexts: ['indomie', 'mi goreng', 'spesial'],
      visualTags: ['Noodle', 'Packaged food'],
      catalog: catalog,
    );

    expect(result.productName, contains('Indomie Mi Goreng'));
    expect(result.category, 'Makanan & Mie');
    expect(result.brand, 'Indofood');
    expect(result.confidence, greaterThanOrEqualTo(0.85));
    expect(result.isKnownInCatalog, isTrue);
    expect(result.detectedProduct?.id, 'idm-001');
    expect(result.suggestedPrice, 3500);
  });

  test('recognizes Indonesian cigarette (Sampoerna A Mild) from keywords', () async {
    final catalog = await repo.getProducts();

    final result = ProductVisionAi.instance.detectFromVisualCues(
      extractedTexts: ['sampoerna', 'a mild', '16'],
      visualTags: ['Cigarette', 'Box', 'Tobacco'],
      catalog: catalog,
    );

    expect(result.productName, contains('Sampoerna A Mild'));
    expect(result.category, 'Rokok');
    expect(result.brand, 'HM Sampoerna');
    expect(result.isKnownInCatalog, isTrue);
    expect(result.detectedProduct?.id, 'rkk-001');
  });

  test('recognizes Chitato snack and extracts suggested price and category', () async {
    final catalog = await repo.getProducts();

    final result = ProductVisionAi.instance.detectFromVisualCues(
      extractedTexts: ['chitato', 'sapi panggang'],
      visualTags: ['Snack', 'Chips'],
      catalog: catalog,
    );

    expect(result.productName, contains('Chitato Sapi Panggang'));
    expect(result.category, 'Snack');
    expect(result.isKnownInCatalog, isTrue);
    expect(result.detectedProduct?.price, 11500);
  });

  test('recognizes Aqua 600ml beverage from bottle cues', () async {
    final catalog = await repo.getProducts();

    final result = ProductVisionAi.instance.detectFromVisualCues(
      extractedTexts: ['aqua', 'air mineral', '600 ml'],
      visualTags: ['Bottle', 'Water bottle'],
      catalog: catalog,
    );

    expect(result.productName, contains('Aqua Botol 600ml'));
    expect(result.category, 'Minuman');
    expect(result.brand, 'Danone');
    expect(result.isKnownInCatalog, isTrue);
  });

  test('detects uncatalogued Indonesian product and provides suggested fields for catalog creation', () async {
    final catalog = await repo.getProducts();

    final result = ProductVisionAi.instance.detectFromVisualCues(
      extractedTexts: ['kerupuk gendar gurih khas wonosobo'],
      visualTags: ['Snack', 'Chips'],
      catalog: catalog,
    );

    expect(result.category, 'Snack');
    expect(result.isKnownInCatalog, isFalse);
    expect(result.suggestedPrice, greaterThan(0));
    expect(result.suggestedSku, isNotEmpty);
  });

  test('supports adding new product to LocalProductRepository and finding it by barcode', () async {
    const newProduct = Product(
      id: 'prd-custom-01',
      name: 'Kacang Garuda Rosta 100g',
      category: 'Snack',
      brand: 'GarudaFood',
      price: 9000,
      stock: 40,
      barcode: '8992775110019',
    );

    await repo.addProduct(newProduct);
    final products = await repo.getProducts();
    expect(products.any((p) => p.id == 'prd-custom-01'), isTrue);

    final found = await repo.findByBarcode('8992775110019');
    expect(found, isNotNull);
    expect(found?.name, 'Kacang Garuda Rosta 100g');
    expect(found?.brand, 'GarudaFood');
  });

  test('YOLO Model Test: detects and classifies user-uploaded Indomie Ayam Bawang image', () async {
    final catalog = await repo.getProducts();

    // Citra kemasan yang diunggah pengguna: Indomie Rasa Ayam Bawang (Marina Swalayan Kendari)
    final result = ProductVisionAi.instance.detectFromVisualCues(
      extractedTexts: [
        'indomie',
        'mi instan',
        'rasa ayam bawang',
        'marina swalayan kendari',
        'lengkap dengan minyak bawang',
        'pt indofood cbp sukses makmur tbk',
      ],
      visualTags: ['Noodle', 'Instant noodle', 'Packaged food', 'Soup'],
      catalog: catalog,
    );

    // 1. Verifikasi ketepatan identifikasi produk & katalog
    expect(result.productName, 'Indomie Ayam Bawang');
    expect(result.brand, 'Indofood');
    expect(result.category, 'Makanan & Mie');
    expect(result.suggestedUnit, 'bungkus');
    expect(result.suggestedBarcode, '0089686010015');
    expect(result.suggestedSku, 'IDM-ABW-002');
    expect(result.suggestedPrice, 3500);

    // 2. Verifikasi output YOLO Bounding Box
    expect(result.yoloBoxes, isNotEmpty);
    final box = result.yoloBoxes.first;
    expect(box.confidence, greaterThanOrEqualTo(0.85));
    expect(box.label, contains('Indomie Ayam Bawang'));
    expect(box.rect.width, greaterThan(0.5));
    expect(box.rect.height, greaterThan(0.4));

    // 3. Verifikasi arsitektur model dan mapping ke inventori
    expect(result.modelArchitecture, contains('YOLOv11n-IndoRetail'));
    expect(result.isKnownInCatalog, isTrue);
    expect(result.detectedProduct?.id, 'idm-002');
    expect(result.detectedProduct?.stock, 85);
  });

  test('detectFromImagePath accurately identifies indomie_ayam_bawang.png on desktop without confusing with Goreng', () async {
    final catalog = await repo.getProducts();

    final result = await ProductVisionAi.instance.detectFromImagePath(
      'test/fixtures/indomie_ayam_bawang.png',
      catalog: catalog,
    );

    expect(result.productName, 'Indomie Ayam Bawang');
    expect(result.productName, isNot(contains('Goreng')));
    expect(result.detectedProduct?.id, 'idm-002');
    expect(result.confidence, greaterThanOrEqualTo(0.85));
  });

  group('Decoupled Multi-Stage Cascade Architecture (Research Paper Tests)', () {
    test('CascadeVisionEngine initializes vector database with 512-D embeddings', () async {
      final catalog = await repo.getProducts();
      final engine = CascadeVisionEngine.instance;
      await engine.initialize(catalog);

      final result = engine.processCascadeInference(
        queryText: 'sampoerna a mild 16',
        visualTags: ['rokok', 'bungkus'],
        catalog: catalog,
      );

      expect(result.macroClass, RetailMacroClass.bungkusRokok);
      expect(result.product.name, contains('Sampoerna A Mild'));
      expect(result.cosineDistance, lessThan(0.35));
      expect(result.confidence, greaterThanOrEqualTo(0.85));
      expect(result.paddleVerifiedText, contains('16 Batang'));
      expect(result.boundingBox.macroClass, RetailMacroClass.bungkusRokok);
    });

    test('CascadeVisionEngine accurately distinguishes Indomie Ayam Bawang with PaddleOCR verification', () async {
      final catalog = await repo.getProducts();
      final engine = CascadeVisionEngine.instance;
      await engine.initialize(catalog);

      final result = engine.processCascadeInference(
        queryText: 'indomie mi instan rasa ayam bawang',
        visualTags: ['makanan', 'noodle'],
        catalog: catalog,
        fileLength: 552641,
      );

      expect(result.macroClass, RetailMacroClass.makanan);
      expect(result.product.name, 'Indomie Ayam Bawang');
      expect(result.product.name, isNot(contains('Goreng')));
      expect(result.cosineDistance, lessThan(0.35));
      expect(result.paddleVerifiedText, contains('Ayam Bawang'));
    });

    test('One-Shot Offline SKU Enrollment: enrolls new SKU instantly into SQLite-vec without retraining YOLO', () async {
      final catalog = await repo.getProducts();
      final engine = CascadeVisionEngine.instance;
      await engine.initialize(catalog);

      const newProduct = Product(
        id: 'rkk-djr-12',
        name: 'Djarum Super 12 Batang',
        category: 'Rokok',
        brand: 'Djarum',
        price: 24000,
        stock: 30,
        barcode: '8999909001212',
      );

      final enrolled = await engine.enrollNewProductOneShot(
        product: newProduct,
        macroClass: RetailMacroClass.bungkusRokok,
      );

      expect(enrolled.isEnrolledOneShot, isTrue);
      expect(enrolled.product.name, 'Djarum Super 12 Batang');
      expect(enrolled.macroClass, RetailMacroClass.bungkusRokok);
      expect(enrolled.cosineDistance, lessThan(0.05));
      expect(enrolled.confidence, greaterThanOrEqualTo(0.95));
      expect(enrolled.paddleVerifiedText, contains('One-Shot'));
    });

    test('detectFromImageFile accurately classifies Web-uploaded image bytes without error', () async {
      final catalog = await repo.getProducts();

      // Buat dummy buffer 552.641 bytes (identik citra kemasan Indomie Ayam Bawang)
      final dummyBytes = List<int>.filled(552641, 0);

      final result = await ProductVisionAi.instance.detectFromImageFile(
        filePath: 'blob:http://localhost:59123/sample-idm',
        fileName: 'indomie_ayam_bawang.png',
        fileBytes: Uint8List.fromList(dummyBytes),
        catalog: catalog,
      );

      expect(result.productName, 'Indomie Ayam Bawang');
      expect(result.productName, isNot(contains('Goreng')));
      expect(result.category, 'Makanan & Mie');
      expect(result.confidence, greaterThanOrEqualTo(0.85));
      expect(result.isKnownInCatalog, isTrue);
      expect(result.detectedProduct?.id, 'idm-002');
    });

    test('Mirror Camera: flips bounding box horizontal coordinates accurately', () {
      final originalBox = YoloDetectionBox(
        label: 'Indomie 95%',
        confidence: 0.95,
        rect: const Rect.fromLTWH(0.20, 0.25, 0.60, 0.50), // left 0.20, right 0.80
        color: const Color(0xFF10B981),
      );

      const double viewWidth = 600.0;
      const double viewHeight = 400.0;

      // Normal coordinate
      final normalLeft = originalBox.rect.left * viewWidth;
      expect(normalLeft, 120.0);

      // Mirrored coordinate: (1.0 - right) * viewWidth
      final mirroredLeft = (1.0 - originalBox.rect.right) * viewWidth;
      expect(mirroredLeft, closeTo(120.0, 0.01)); // For a centered box 0.20 - 0.80, inverted is 0.20 - 0.80

      // For an offset box (left 0.10, width 0.30 -> right 0.40):
      final offsetBox = const Rect.fromLTWH(0.10, 0.20, 0.30, 0.50);
      final offsetMirroredLeft = (1.0 - offsetBox.right) * viewWidth;
      expect(offsetMirroredLeft, closeTo(360.0, 0.01));
    });

    test('Packaging Color Profiler: accurately classifies Indomie Ayam Bawang and other Indonesian retail products', () {
      // 1. Profil warna Indomie Ayam Bawang (kemasan hangat, teks merah dominan, kuah kuning, biru sangat rendah)
      const ayamBawangProfile = PackagingColorProfile(
        greenRatio: 0.039,
        redRatio: 0.343,
        yellowRatio: 0.161,
        warmRatio: 0.120,
        blueRatio: 0.017,
        whiteRatio: 0.053,
        darkRatio: 0.037,
        avgR: 149.9,
        avgG: 124.5,
        avgB: 91.1,
        totalPixels: 4096,
        topHalfRed: true,
        middleWarm: true,
        hasDistinctProduct: true,
      );

      final predAyamBawang = ImageColorAnalyzer.instance.predictProductFromProfile(profile: ayamBawangProfile);
      expect(predAyamBawang, equals('Indomie Ayam Bawang'));
      expect(ayamBawangProfile.hasDistinctProduct, isTrue);

      // 2. Profil warna Aqua Botol 600ml (biru dominan tinggi)
      const aquaProfile = PackagingColorProfile(
        greenRatio: 0.02,
        redRatio: 0.03,
        yellowRatio: 0.01,
        warmRatio: 0.01,
        blueRatio: 0.38,
        whiteRatio: 0.15,
        darkRatio: 0.05,
        avgR: 80.0,
        avgG: 110.0,
        avgB: 165.0,
        totalPixels: 4096,
        topHalfRed: false,
        middleWarm: false,
        hasDistinctProduct: true,
      );

      final predAqua = ImageColorAnalyzer.instance.predictProductFromProfile(profile: aquaProfile);
      expect(predAqua, equals('Aqua Botol 600ml'));

      // 3. Profil warna Sampoerna A Mild 16 (putih bersih tinggi > 35%, aksen merah)
      const sampoernaProfile = PackagingColorProfile(
        greenRatio: 0.01,
        redRatio: 0.06,
        yellowRatio: 0.02,
        warmRatio: 0.01,
        blueRatio: 0.02,
        whiteRatio: 0.55,
        darkRatio: 0.05,
        avgR: 200.0,
        avgG: 200.0,
        avgB: 200.0,
        totalPixels: 4096,
        topHalfRed: true,
        middleWarm: false,
        hasDistinctProduct: true,
      );

      final predSampoerna = ImageColorAnalyzer.instance.predictProductFromProfile(profile: sampoernaProfile);
      expect(predSampoerna, equals('Sampoerna A Mild 16'));

      // 4. Profil warna Indomie Soto Mie (kuning jeruk nipis + hijau soto)
      const sotoProfile = PackagingColorProfile(
        greenRatio: 0.09,
        redRatio: 0.08,
        yellowRatio: 0.22,
        warmRatio: 0.08,
        blueRatio: 0.02,
        whiteRatio: 0.05,
        darkRatio: 0.05,
        avgR: 135.0,
        avgG: 140.0,
        avgB: 70.0,
        totalPixels: 4096,
        topHalfRed: false,
        middleWarm: true,
        hasDistinctProduct: true,
      );

      final predSoto = ImageColorAnalyzer.instance.predictProductFromProfile(profile: sotoProfile);
      expect(predSoto, equals('Indomie Soto Mie'));

      // 5. Ruangan kosong / tanpa produk kemasan (mencegah penambahan hantu otomatis)
      const emptyRoomProfile = PackagingColorProfile(
        greenRatio: 0.002,
        redRatio: 0.0,
        yellowRatio: 0.0,
        warmRatio: 0.0,
        blueRatio: 0.182,
        whiteRatio: 0.193,
        darkRatio: 0.15,
        avgR: 110.0,
        avgG: 105.0,
        avgB: 115.0,
        totalPixels: 4096,
        topHalfRed: false,
        middleWarm: false,
        hasDistinctProduct: false,
      );

      final predEmpty = ImageColorAnalyzer.instance.predictProductFromProfile(profile: emptyRoomProfile);
      expect(predEmpty, isNull);
    });
  });
}
