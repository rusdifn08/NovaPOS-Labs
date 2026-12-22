import '../models/retail_product_metadata.dart';
import '../../../pos/domain/entities/product.dart';

/// Database offline master produk retail FMCG Indonesia berdasarkan barcode EAN-13 GS1.
/// Memungkinkan deteksi seketika nama, merek, harga eceran tertinggi/pasar, dan satuan produk
/// tanpa memerlukan koneksi internet sama sekali.
class IndonesianRetailBarcodeDatabase {
  const IndonesianRetailBarcodeDatabase._();

  static final List<RetailProductMetadata> _catalog = [
    // 🍜 MIE INSTAN & MAKANAN
    const RetailProductMetadata(
      barcode: '8998866200226',
      name: 'Indomie Mi Goreng Spesial 85g',
      brand: 'Indofood',
      category: 'Makanan',
      defaultPrice: 3500,
      defaultCost: 2900,
      unit: 'bungkus',
      sku: 'IND-MGR-85',
      description: 'Mie instan goreng legendaris nomor 1 Indonesia.',
    ),
    const RetailProductMetadata(
      barcode: '8998866200224',
      name: 'Indomie Mi Goreng Spesial 85g (Kemasan Standar)',
      brand: 'Indofood',
      category: 'Makanan',
      defaultPrice: 3500,
      defaultCost: 2900,
      unit: 'bungkus',
      sku: 'IND-MGR-85-A',
      description: 'Mie instan goreng legendaris nomor 1 Indonesia.',
    ),
    const RetailProductMetadata(
      barcode: '0089686010924',
      name: 'Indomie Mi Goreng Spesial 85g (UPC-EAN)',
      brand: 'Indofood',
      category: 'Makanan',
      defaultPrice: 3500,
      defaultCost: 2900,
      unit: 'bungkus',
      sku: 'IND-MGR-85-ALT',
      description: 'Indomie Mi Goreng format barcode ekspor/lokal Indofood.',
    ),
    const RetailProductMetadata(
      barcode: '8998866200057',
      name: 'Indomie Kuah Rasa Ayam Bawang 69g',
      brand: 'Indofood',
      category: 'Makanan',
      defaultPrice: 3500,
      defaultCost: 2900,
      unit: 'bungkus',
      sku: 'IND-ABW-69',
      description: 'Mie kuah kaldu ayam dan minyak bawang gurih.',
    ),
    const RetailProductMetadata(
      barcode: '0089686010320',
      name: 'Indomie Kuah Rasa Ayam Bawang 69g (UPC-EAN)',
      brand: 'Indofood',
      category: 'Makanan',
      defaultPrice: 3500,
      defaultCost: 2900,
      unit: 'bungkus',
      sku: 'IND-ABW-69-ALT',
      description: 'Indomie Rasa Ayam Bawang kemasan retail modern.',
    ),
    const RetailProductMetadata(
      barcode: '8998866200064',
      name: 'Indomie Kuah Rasa Soto Mie 70g',
      brand: 'Indofood',
      category: 'Makanan',
      defaultPrice: 3500,
      defaultCost: 2900,
      unit: 'bungkus',
      sku: 'IND-STM-70',
      description: 'Mie kuah rasa soto mie khas Indonesia dengan jeruk nipis.',
    ),
    const RetailProductMetadata(
      barcode: '8998866200071',
      name: 'Indomie Kuah Kari Ayam 72g',
      brand: 'Indofood',
      category: 'Makanan',
      defaultPrice: 3500,
      defaultCost: 2900,
      unit: 'bungkus',
      sku: 'IND-KRY-72',
      description: 'Mie kuah bumbu kari kental kaya rempah.',
    ),
    const RetailProductMetadata(
      barcode: '8998866200446',
      name: 'Pop Mie Rasa Ayam Bawang Cup 75g',
      brand: 'Indofood',
      category: 'Makanan',
      defaultPrice: 5500,
      defaultCost: 4500,
      unit: 'cup',
      sku: 'POP-ABW-75',
      description: 'Mie instan seduh praktis dalam kemasan cup.',
    ),
    const RetailProductMetadata(
      barcode: '8998888120012',
      name: 'Mie Sedaap Goreng Kriuk 90g',
      brand: 'Wings Food',
      category: 'Makanan',
      defaultPrice: 3500,
      defaultCost: 2900,
      unit: 'bungkus',
      sku: 'SDP-MGR-90',
      description: 'Mie goreng dengan taburan kriuk renyah.',
    ),
    const RetailProductMetadata(
      barcode: '8998888120029',
      name: 'Mie Sedaap Soto Madura 75g',
      brand: 'Wings Food',
      category: 'Makanan',
      defaultPrice: 3500,
      defaultCost: 2900,
      unit: 'bungkus',
      sku: 'SDP-STM-75',
      description: 'Mie kuah soto dengan koya gurih melimpah.',
    ),

    // 🥤 AIR MINERAL & MINUMAN SEGAR
    const RetailProductMetadata(
      barcode: '8886008101053',
      name: 'Aqua Air Mineral 600ml',
      brand: 'Danone Aqua',
      category: 'Minuman',
      defaultPrice: 3500,
      defaultCost: 2600,
      unit: 'botol',
      sku: 'AQU-600',
      description: 'Air mineral pegunungan alami botol 600ml.',
    ),
    const RetailProductMetadata(
      barcode: '8886008101015',
      name: 'Aqua Air Mineral 1500ml',
      brand: 'Danone Aqua',
      category: 'Minuman',
      defaultPrice: 6500,
      defaultCost: 5100,
      unit: 'botol',
      sku: 'AQU-1500',
      description: 'Air mineral kemasan botol besar 1.5 Liter.',
    ),
    const RetailProductMetadata(
      barcode: '8996001600269',
      name: 'Le Minerale 600ml',
      brand: 'Mayora',
      category: 'Minuman',
      defaultPrice: 3500,
      defaultCost: 2600,
      unit: 'botol',
      sku: 'LEM-600',
      description: 'Air mineral dengan rasa manis alami mineral esensial.',
    ),
    const RetailProductMetadata(
      barcode: '8992753211116',
      name: 'Teh Botol Sosro Kotak 250ml',
      brand: 'Sosro',
      category: 'Minuman',
      defaultPrice: 4000,
      defaultCost: 3200,
      unit: 'kotak',
      sku: 'TBS-250',
      description: 'Teh melati manis asli Indonesia dalam kotak tetrapak.',
    ),
    const RetailProductMetadata(
      barcode: '8996001414002',
      name: 'Teh Pucuk Harum 350ml',
      brand: 'Mayora',
      category: 'Minuman',
      defaultPrice: 4000,
      defaultCost: 3100,
      unit: 'botol',
      sku: 'TPC-350',
      description: 'Teh dari pucuk daun teh pilihan dengan aroma melati.',
    ),
    const RetailProductMetadata(
      barcode: '8992741910113',
      name: 'Ultra Milk Cokelat 250ml',
      brand: 'Ultra Jaya',
      category: 'Minuman',
      defaultPrice: 6500,
      defaultCost: 5300,
      unit: 'kotak',
      sku: 'UMK-COK-250',
      description: 'Susu UHT sapi segar rasa cokelat lezat.',
    ),
    const RetailProductMetadata(
      barcode: '8992741910014',
      name: 'Ultra Milk Full Cream Plain 250ml',
      brand: 'Ultra Jaya',
      category: 'Minuman',
      defaultPrice: 6500,
      defaultCost: 5300,
      unit: 'kotak',
      sku: 'UMK-PLN-250',
      description: 'Susu sapi segar murni tanpa gula tambahan.',
    ),
    const RetailProductMetadata(
      barcode: '8992775211112',
      name: 'Pocari Sweat Botol 500ml',
      brand: 'Otsuka',
      category: 'Minuman',
      defaultPrice: 7500,
      defaultCost: 6100,
      unit: 'botol',
      sku: 'POC-500',
      description: 'Minuman isotonik pengganti ion tubuh yang hilang.',
    ),
    const RetailProductMetadata(
      barcode: '7613035345684',
      name: 'Nestle Bear Brand Susu Steril 189ml',
      brand: 'Nestle',
      category: 'Minuman',
      defaultPrice: 10500,
      defaultCost: 9100,
      unit: 'kaleng',
      sku: 'BBR-189',
      description: 'Susu beruang murni 100% tanpa bahan pengawet.',
    ),
    const RetailProductMetadata(
      barcode: '8992761011113',
      name: 'Kopi Kapal Api Special Mix 24g (Renceng)',
      brand: 'Kapal Api',
      category: 'Minuman',
      defaultPrice: 2000,
      defaultCost: 1500,
      unit: 'sachet',
      sku: 'KPL-MIX-24',
      description: 'Kopi hitam bubuk berpadu dengan gula murni.',
    ),
    const RetailProductMetadata(
      barcode: '8992761132016',
      name: 'Good Day Moccacino Botol 250ml',
      brand: 'Kapal Api',
      category: 'Minuman',
      defaultPrice: 7000,
      defaultCost: 5600,
      unit: 'botol',
      sku: 'GDD-MOC-250',
      description: 'Minuman kopi susu rasa cokelat moka nikmat.',
    ),

    // 🍿 SNACK, COKELAT & BISKUIT
    const RetailProductMetadata(
      barcode: '8998866100111',
      name: 'Chitato Sapi Panggang 68g',
      brand: 'Indofood Snack',
      category: 'Snack',
      defaultPrice: 11000,
      defaultCost: 8900,
      unit: 'bungkus',
      sku: 'CHT-BBQ-68',
      description: 'Keripik kentang bergelombang rasa beef barbecue.',
    ),
    const RetailProductMetadata(
      barcode: '8991001100223',
      name: 'SilverQueen Cashew Milk Chocolate 58g',
      brand: 'Delfi / Ceres',
      category: 'Snack',
      defaultPrice: 16500,
      defaultCost: 13500,
      unit: 'batang',
      sku: 'SLV-CSH-58',
      description: 'Cokelat susu klasik dengan kacang mede utuh gurih.',
    ),
    const RetailProductMetadata(
      barcode: '8996001300015',
      name: 'Beng-Beng Chocolate Wafer 25g',
      brand: 'Mayora',
      category: 'Snack',
      defaultPrice: 2500,
      defaultCost: 1900,
      unit: 'pcs',
      sku: 'BNG-BNG-25',
      description: 'Wafer berlapis karamel, crispy beras, dan cokelat tebal.',
    ),
    const RetailProductMetadata(
      barcode: '8996001350027',
      name: 'Biskuit Roma Kelapa 300g',
      brand: 'Mayora',
      category: 'Snack',
      defaultPrice: 12000,
      defaultCost: 9800,
      unit: 'bungkus',
      sku: 'ROM-KLP-300',
      description: 'Biskuit renyah gurih rasa kelapa asli kaya vitamin.',
    ),
    const RetailProductMetadata(
      barcode: '8993175538059',
      name: 'Nabati Wafer Richeese Keju 50g',
      brand: 'Nabati',
      category: 'Snack',
      defaultPrice: 4000,
      defaultCost: 3100,
      unit: 'bungkus',
      sku: 'NAB-KJU-50',
      description: 'Wafer renyah dengan krim keju gurih khas Richeese.',
    ),

    // 🍚 SEMBAKO, SUSU KENTAL & DAPUR
    const RetailProductMetadata(
      barcode: '8992741100118',
      name: 'Indomilk Kental Manis Putih 370g',
      brand: 'Indolakto',
      category: 'Sembako',
      defaultPrice: 12500,
      defaultCost: 10400,
      unit: 'kaleng',
      sku: 'IDM-SKM-370',
      description: 'Susu kental manis gurih untuk martabak, es campur & kopi.',
    ),
    const RetailProductMetadata(
      barcode: '8999999530014',
      name: 'Sunlight Jeruk Nipis 750ml Refill',
      brand: 'Unilever',
      category: 'Kebersihan',
      defaultPrice: 14000,
      defaultCost: 11500,
      unit: 'pouch',
      sku: 'SNL-750',
      description: 'Sabun cuci piring pembersih lemak membandel jeruk nipis.',
    ),
    const RetailProductMetadata(
      barcode: '8999999520022',
      name: 'Rinso Anti Noda Deterjen Bubuk 770g',
      brand: 'Unilever',
      category: 'Kebersihan',
      defaultPrice: 22000,
      defaultCost: 18200,
      unit: 'bungkus',
      sku: 'RNS-770',
      description: 'Deterjen konsentrat penghilang noda dalam 1 kali kucek.',
    ),
    const RetailProductMetadata(
      barcode: '8999999001019',
      name: 'Pepsodent Pencegah Gigi Berlubang 190g',
      brand: 'Unilever',
      category: 'Kebersihan',
      defaultPrice: 14500,
      defaultCost: 11900,
      unit: 'tube',
      sku: 'PEP-190',
      description: 'Pasta gigi aktif micro calcium & pro-fluoride complex.',
    ),
    const RetailProductMetadata(
      barcode: '8999999510016',
      name: 'Lifebuoy Sabun Mandi Batang Total 10 110g',
      brand: 'Unilever',
      category: 'Kebersihan',
      defaultPrice: 4500,
      defaultCost: 3500,
      unit: 'batang',
      sku: 'LFB-TOT-110',
      description: 'Sabun antibakteri perlindungan keluarga 10 kuman penyakit.',
    ),

    // 🚬 ROKOK & TOBACCO RETAIL
    const RetailProductMetadata(
      barcode: '8992734016167',
      name: 'Sampoerna A Mild 16 Batang',
      brand: 'Sampoerna / Philip Morris',
      category: 'Rokok',
      defaultPrice: 35000,
      defaultCost: 32500,
      unit: 'bungkus',
      sku: 'SAM-AML-16',
      description: 'Rokok Sigaret Kretek Mesin (SKM) Mild terpopuler.',
    ),
    const RetailProductMetadata(
      barcode: '8992696404169',
      name: 'Gudang Garam Surya 16 Batang',
      brand: 'Gudang Garam',
      category: 'Rokok',
      defaultPrice: 34000,
      defaultCost: 31800,
      unit: 'bungkus',
      sku: 'GG-SRY-16',
      description: 'Rokok kretek filter aroma cengkeh istimewa Surya 16.',
    ),
    const RetailProductMetadata(
      barcode: '8992688001123',
      name: 'Djarum Super 12 Batang',
      brand: 'Djarum',
      category: 'Rokok',
      defaultPrice: 24000,
      defaultCost: 22200,
      unit: 'bungkus',
      sku: 'DJR-SUP-12',
      description: 'Rokok kretek legendaris tembakau boyolali cengkeh kudus.',
    ),
    const RetailProductMetadata(
      barcode: '7622100815124',
      name: 'Marlboro Red 20 Batang',
      brand: 'Philip Morris',
      category: 'Rokok',
      defaultPrice: 44000,
      defaultCost: 41000,
      unit: 'bungkus',
      sku: 'MLB-RED-20',
      description: 'Rokok putih rasa kuat standar internasional.',
    ),
    const RetailProductMetadata(
      barcode: '8992734120123',
      name: 'Dji Sam Soe 234 12 Batang (Kretek Tangan)',
      brand: 'Sampoerna',
      category: 'Rokok',
      defaultPrice: 21000,
      defaultCost: 19400,
      unit: 'bungkus',
      sku: 'DSS-234-12',
      description: 'King of Kretek sigaret kretek tangan tanpa filter.',
    ),
  ];

  /// Mengambil seluruh database lokal offline.
  static List<RetailProductMetadata> get allProducts => List.unmodifiable(_catalog);

  /// Mencari produk retail berdasarkan barcode persis atau varian tanpa leading zero.
  static RetailProductMetadata? findByBarcode(String rawBarcode) {
    final clean = rawBarcode.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.isEmpty) return null;

    // 1. Cek exact match
    for (final item in _catalog) {
      if (item.barcode == clean || item.effectiveSku.toLowerCase() == clean.toLowerCase()) {
        return item;
      }
    }

    // 2. Cek match tanpa leading zero (misal UPC 12-digit vs EAN 13-digit)
    final noLeadingZeros = clean.replaceFirst(RegExp(r'^0+'), '');
    for (final item in _catalog) {
      final itemClean = item.barcode.replaceAll(RegExp(r'[^0-9]'), '');
      final itemNoLeading = itemClean.replaceFirst(RegExp(r'^0+'), '');
      if (itemNoLeading == noLeadingZeros && itemNoLeading.isNotEmpty) {
        return item;
      }
    }

    return null;
  }

  /// Pencarian fleksibel berdasarkan teks (nama produk, merek, atau barcode).
  static List<RetailProductMetadata> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return allProducts;

    return _catalog.where((item) {
      return item.name.toLowerCase().contains(q) ||
          item.brand.toLowerCase().contains(q) ||
          item.barcode.contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.effectiveSku.toLowerCase().contains(q);
    }).toList();
  }

  /// Konversi metadata ke entitas `Product` siap pakai untuk POS dan Inventori Toko.
  static Product toProductEntity(
    RetailProductMetadata meta, {
    int? customPrice,
    int? customStock,
    String? customLocation,
  }) {
    return Product(
      id: 'prod-${meta.barcode}',
      name: meta.name,
      category: meta.category,
      price: customPrice ?? meta.defaultPrice,
      stock: customStock ?? 24,
      sku: meta.effectiveSku,
      barcode: meta.barcode,
      brand: meta.brand,
      unit: meta.unit,
      imageUrl: meta.imageUrl,
    );
  }
}
