import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

class LocalProductRepository implements ProductRepository {
  const LocalProductRepository();
  static const LocalProductRepository instance = LocalProductRepository();

  // In-memory runtime storage so newly added products persist within app session
  static final List<Product> _runtimeProducts = <Product>[..._seedCatalog];

  List<Product> getAllProducts() => List.unmodifiable(_runtimeProducts);

  static const List<Product> _seedCatalog = <Product>[
    // 🍜 MIE & MAKANAN
    Product(
      id: 'idm-001',
      name: 'Indomie Mi Goreng Original',
      category: 'Makanan & Mie',
      brand: 'Indofood',
      price: 3500,
      stock: 120,
      sku: 'IDM-GOR-001',
      barcode: '0089686010947',
      unit: 'bungkus',
    ),
    Product(
      id: 'idm-002',
      name: 'Indomie Ayam Bawang',
      category: 'Makanan & Mie',
      brand: 'Indofood',
      price: 3500,
      stock: 85,
      sku: 'IDM-ABW-002',
      barcode: '0089686010015',
      unit: 'bungkus',
    ),
    Product(
      id: 'idm-003',
      name: 'Indomie Soto Mie',
      category: 'Makanan & Mie',
      brand: 'Indofood',
      price: 3500,
      stock: 90,
      sku: 'IDM-SOT-003',
      barcode: '0089686010343',
      unit: 'bungkus',
    ),
    Product(
      id: 'idm-004',
      name: 'Indomie Kari Ayam',
      category: 'Makanan & Mie',
      brand: 'Indofood',
      price: 3500,
      stock: 75,
      sku: 'IDM-KRI-004',
      barcode: '0089686010527',
      unit: 'bungkus',
    ),
    Product(
      id: 'idm-005',
      name: 'Mie Sedaap Goreng',
      category: 'Makanan & Mie',
      brand: 'Wings Food',
      price: 3500,
      stock: 95,
      sku: 'SDP-GOR-005',
      barcode: '8998866200234',
      unit: 'bungkus',
    ),
    Product(
      id: 'idm-006',
      name: 'Pop Mie Rasa Ayam',
      category: 'Makanan & Mie',
      brand: 'Indofood',
      price: 5500,
      stock: 45,
      sku: 'POP-AYM-006',
      barcode: '0089686060027',
      unit: 'cup',
    ),

    // 🥔 SNACK & BISKUIT
    Product(
      id: 'snk-001',
      name: 'Chitato Sapi Panggang 68g',
      category: 'Snack',
      brand: 'Indofood',
      price: 11500,
      stock: 50,
      sku: 'CHT-SP-001',
      barcode: '0089686598896',
      unit: 'bungkus',
    ),
    Product(
      id: 'snk-002',
      name: 'Qtela Singkong Balado 60g',
      category: 'Snack',
      brand: 'Indofood',
      price: 7500,
      stock: 60,
      sku: 'QTL-BLD-002',
      barcode: '0089686611618',
      unit: 'bungkus',
    ),
    Product(
      id: 'snk-003',
      name: 'Taro Net Seaweed 65g',
      category: 'Snack',
      brand: 'Taro',
      price: 6500,
      stock: 40,
      sku: 'TRO-SWD-003',
      barcode: '8992753110018',
      unit: 'bungkus',
    ),
    Product(
      id: 'snk-004',
      name: 'Beng-Beng 3in1 Chocolate',
      category: 'Snack',
      brand: 'Mayora',
      price: 2500,
      stock: 150,
      sku: 'BNG-3IN1-004',
      barcode: '8996001301142',
      unit: 'pcs',
    ),
    Product(
      id: 'snk-005',
      name: 'SilverQueen Cashew 58g',
      category: 'Snack',
      brand: 'SilverQueen',
      price: 16500,
      stock: 35,
      sku: 'SQN-CSH-005',
      barcode: '8991001111289',
      unit: 'bar',
    ),
    Product(
      id: 'snk-006',
      name: 'Roma Kelapa Biskuit 300g',
      category: 'Snack',
      brand: 'Mayora',
      price: 10500,
      stock: 30,
      sku: 'RMA-KLP-006',
      barcode: '8996001300015',
      unit: 'bungkus',
    ),
    Product(
      id: 'snk-007',
      name: 'Oreo Vanilla 123g',
      category: 'Snack',
      brand: 'Mondelez',
      price: 9500,
      stock: 48,
      sku: 'ORO-VAN-007',
      barcode: '8992760221028',
      unit: 'bungkus',
    ),
    Product(
      id: 'snk-008',
      name: 'Tango Wafer Chocolate 130g',
      category: 'Snack',
      brand: 'Orang Tua',
      price: 7500,
      stock: 55,
      sku: 'TNG-WFR-008',
      barcode: '8991102374309',
      unit: 'bungkus',
    ),

    // 🥤 MINUMAN
    Product(
      id: 'drk-001',
      name: 'Aqua Botol 600ml',
      category: 'Minuman',
      brand: 'Danone',
      price: 3500,
      stock: 140,
      sku: 'AQU-600-001',
      barcode: '8886008101053',
      unit: 'botol',
    ),
    Product(
      id: 'drk-002',
      name: 'Teh Botol Sosro Kotak 250ml',
      category: 'Minuman',
      brand: 'Sosro',
      price: 4000,
      stock: 80,
      sku: 'SSR-TB-002',
      barcode: '8992723000016',
      unit: 'kotak',
    ),
    Product(
      id: 'drk-003',
      name: 'Teh Pucuk Harum Jasmine 350ml',
      category: 'Minuman',
      brand: 'Mayora',
      price: 4000,
      stock: 95,
      sku: 'PCH-JAS-003',
      barcode: '8996001600146',
      unit: 'botol',
    ),
    Product(
      id: 'drk-004',
      name: 'Ultra Milk Cokelat 250ml',
      category: 'Minuman',
      brand: 'Ultrajaya',
      price: 6500,
      stock: 65,
      sku: 'ULT-COK-004',
      barcode: '8992741911116',
      unit: 'kotak',
    ),
    Product(
      id: 'drk-005',
      name: 'Good Day Cappuccino 250ml',
      category: 'Minuman',
      brand: 'Kapal Api',
      price: 7000,
      stock: 50,
      sku: 'GDD-CAP-005',
      barcode: '8991002133822',
      unit: 'botol',
    ),
    Product(
      id: 'drk-006',
      name: 'Pocari Sweat Botol 500ml',
      category: 'Minuman',
      brand: 'Otsuka',
      price: 8000,
      stock: 55,
      sku: 'PCR-500-006',
      barcode: '8997035563414',
      unit: 'botol',
    ),
    Product(
      id: 'drk-007',
      name: 'Kopi Kapal Api Special Mix',
      category: 'Minuman',
      brand: 'Kapal Api',
      price: 2000,
      stock: 200,
      sku: 'KPL-MIX-007',
      barcode: '8991002103238',
      unit: 'sachet',
    ),

    // 🚬 ROKOK INDONESIA
    Product(
      id: 'rkk-001',
      name: 'Sampoerna A Mild 16',
      category: 'Rokok',
      brand: 'HM Sampoerna',
      price: 34000,
      stock: 60,
      sku: 'SMP-AML-001',
      barcode: '8992933111115',
      unit: 'bungkus',
    ),
    Product(
      id: 'rkk-002',
      name: 'Gudang Garam Surya 16',
      category: 'Rokok',
      brand: 'Gudang Garam',
      price: 33500,
      stock: 55,
      sku: 'GDG-SRY-002',
      barcode: '8998989100139',
      unit: 'bungkus',
    ),
    Product(
      id: 'rkk-003',
      name: 'Djarum Super 12',
      category: 'Rokok',
      brand: 'Djarum',
      price: 23000,
      stock: 50,
      sku: 'DJR-SPR-003',
      barcode: '8992734000108',
      unit: 'bungkus',
    ),
    Product(
      id: 'rkk-004',
      name: 'Marlboro Red 20',
      category: 'Rokok',
      brand: 'Philip Morris',
      price: 42000,
      stock: 35,
      sku: 'MLB-RED-004',
      barcode: '7622100902348',
      unit: 'bungkus',
    ),
    Product(
      id: 'rkk-005',
      name: 'Dji Sam Soe 234 Kretek',
      category: 'Rokok',
      brand: 'HM Sampoerna',
      price: 21000,
      stock: 40,
      sku: 'DSS-234-005',
      barcode: '8992933100102',
      unit: 'bungkus',
    ),

    // 🌾 SEMBAKO
    Product(
      id: 'smb-001',
      name: 'Minyak Goreng Bimoli 1L',
      category: 'Sembako',
      brand: 'Salim Ivomas',
      price: 21000,
      stock: 40,
      sku: 'BML-OIL-001',
      barcode: '8998888111222',
      unit: 'pouch',
    ),
    Product(
      id: 'smb-002',
      name: 'Bango Kecap Manis 520ml',
      category: 'Sembako',
      brand: 'Unilever',
      price: 24500,
      stock: 35,
      sku: 'BNG-KCP-002',
      barcode: '8999999052218',
      unit: 'pouch',
    ),
    Product(
      id: 'smb-003',
      name: 'Gula Pasir Gulaku Premium 1kg',
      category: 'Sembako',
      brand: 'Sugar Group',
      price: 18000,
      stock: 50,
      sku: 'GLK-1KG-003',
      barcode: '8993175110123',
      unit: 'bungkus',
    ),

    // 🎁 PAKET HEMAT
    Product(
      id: 'pkt-001',
      name: 'Paket Anak Kos (3 Mie + Teh Pucuk)',
      category: 'Paket',
      brand: 'Supernova',
      price: 13500,
      stock: 25,
      type: ProductType.package,
      sku: 'PKT-KOS-001',
      barcode: '990001000001',
      unit: 'paket',
    ),
  ];

  @override
  Future<List<Product>> getProducts() async =>
      List.unmodifiable(_runtimeProducts);

  @override
  Future<void> addProduct(Product product) async {
    final idx = _runtimeProducts.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      _runtimeProducts[idx] = product;
    } else {
      _runtimeProducts.insert(0, product);
    }
  }

  @override
  Future<Product?> findByBarcode(String barcode) async {
    final cleaned = barcode.trim();
    if (cleaned.isEmpty) return null;
    return _runtimeProducts.cast<Product?>().firstWhere(
          (p) => p?.barcode == cleaned || p?.sku.toLowerCase() == cleaned.toLowerCase(),
          orElse: () => null,
        );
  }
}
