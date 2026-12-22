import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:supernova_pos/features/barcode/domain/models/barcode_scan_result.dart';
import 'package:supernova_pos/features/barcode/domain/services/gs1_indonesia_validator.dart';
import 'package:supernova_pos/features/barcode/domain/services/indonesian_retail_barcode_database.dart';

void main() {
  group('Gs1IndonesiaValidator Tests', () {
    test('Verifies Indonesian prefix 899 correctly', () {
      expect(Gs1IndonesiaValidator.isIndonesianPrefix('8998866200224'), isTrue);
      expect(Gs1IndonesiaValidator.isIndonesianPrefix('8992753211116'), isTrue);
      expect(Gs1IndonesiaValidator.isIndonesianPrefix('089686010924'), isFalse);
      expect(Gs1IndonesiaValidator.isIndonesianPrefix('7622100815124'), isFalse);
    });

    test('Validates EAN-13 Modulo 10 check digits correctly', () {
      // Indomie Mi Goreng Spesial: 8998866200226 -> Modulo-10 Check digit is 6
      expect(Gs1IndonesiaValidator.isValidEan13('8998866200226'), isTrue);

      // Aqua 600ml: 8886008101053 -> Modulo-10 Check digit is 3
      expect(Gs1IndonesiaValidator.isValidEan13('8886008101053'), isTrue);

      // Wrong check digit
      expect(Gs1IndonesiaValidator.isValidEan13('8998866200229'), isFalse);

      // Wrong length
      expect(Gs1IndonesiaValidator.isValidEan13('89988662002'), isFalse);
    });

    test('Formats EAN-13 string with visual group spaces', () {
      final formatted = Gs1IndonesiaValidator.formatEan13('8998866200224');
      expect(formatted, equals('8 998866 200224'));
    });

    test('Identifies country prefix descriptions', () {
      expect(
        Gs1IndonesiaValidator.getCountryPrefixDescription('8998866200224'),
        contains('Indonesia (GS1 Prefix 899)'),
      );
      expect(
        Gs1IndonesiaValidator.getCountryPrefixDescription('8886008101053'),
        contains('Singapura'),
      );
      expect(
        Gs1IndonesiaValidator.getCountryPrefixDescription('7613035345684'),
        contains('Internasional'),
      );
    });
  });

  group('IndonesianRetailBarcodeDatabase Tests', () {
    test('Finds Indomie Mi Goreng by barcode', () {
      final item =
          IndonesianRetailBarcodeDatabase.findByBarcode('8998866200224');
      expect(item, isNotNull);
      expect(item!.name, contains('Indomie Mi Goreng'));
      expect(item.brand, equals('Indofood'));
      expect(item.category, equals('Makanan'));
      expect(item.defaultPrice, equals(3500));
    });

    test('Finds Aqua 600ml by barcode', () {
      final item =
          IndonesianRetailBarcodeDatabase.findByBarcode('8886008101053');
      expect(item, isNotNull);
      expect(item!.name, contains('Aqua Air Mineral 600ml'));
      expect(item.brand, contains('Danone Aqua'));
      expect(item.category, equals('Minuman'));
    });

    test('Finds Teh Botol Sosro by barcode', () {
      final item =
          IndonesianRetailBarcodeDatabase.findByBarcode('8992753211116');
      expect(item, isNotNull);
      expect(item!.name, contains('Teh Botol Sosro'));
      expect(item.category, equals('Minuman'));
    });

    test('Search products by keyword', () {
      final results = IndonesianRetailBarcodeDatabase.search('Indomie');
      expect(results.length, greaterThanOrEqualTo(4));
      expect(results.any((p) => p.name.contains('Ayam Bawang')), isTrue);
    });

    test('Converts RetailProductMetadata to Product entity', () {
      final meta =
          IndonesianRetailBarcodeDatabase.findByBarcode('8998866200226')!;
      final prod = IndonesianRetailBarcodeDatabase.toProductEntity(
        meta,
        customPrice: 4000,
        customStock: 50,
      );

      expect(prod.id, equals('prod-8998866200226'));
      expect(prod.name, equals('Indomie Mi Goreng Spesial 85g'));
      expect(prod.price, equals(4000));
      expect(prod.stock, equals(50));
      expect(prod.barcode, equals('8998866200226'));
      expect(prod.brand, equals('Indofood'));
    });
  });

  group('BarcodeScanResult Model Tests', () {
    test('Parses raw barcode and builds valid result', () {
      final scan = BarcodeScanResult.fromRaw(
        rawCode: '8998866200226',
        format: BarcodeFormat.ean13,
      );

      expect(scan.rawCode, equals('8998866200226'));
      expect(scan.isIndonesianGs1, isTrue);
      expect(scan.isValidGs1, isTrue);
      expect(scan.formatLabel, contains('EAN-13 Indonesia (GS1 899)'));
      expect(scan.formattedCode, equals('8 998866 200226'));
    });
  });
}
