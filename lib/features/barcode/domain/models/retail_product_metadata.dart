/// Metadata master produk retail FMCG Indonesia berdasarkan standar barcode EAN-13 GS1.
class RetailProductMetadata {
  const RetailProductMetadata({
    required this.barcode,
    required this.name,
    required this.brand,
    required this.category,
    required this.defaultPrice,
    required this.defaultCost,
    this.unit = 'pcs',
    this.sku = '',
    this.description = '',
    this.imageUrl = '',
  });

  final String barcode;
  final String name;
  final String brand;
  final String category;
  final int defaultPrice;
  final int defaultCost;
  final String unit;
  final String sku;
  final String description;
  final String imageUrl;

  String get effectiveSku =>
      sku.isNotEmpty ? sku : 'SKU-${barcode.replaceAll(RegExp(r'[^0-9]'), '')}';

  Map<String, dynamic> toMap() => {
        'barcode': barcode,
        'name': name,
        'brand': brand,
        'category': category,
        'default_price': defaultPrice,
        'default_cost': defaultCost,
        'unit': unit,
        'sku': effectiveSku,
        'description': description,
        'image_url': imageUrl,
      };

  factory RetailProductMetadata.fromMap(Map<String, dynamic> map) =>
      RetailProductMetadata(
        barcode: (map['barcode'] as String?) ?? '',
        name: (map['name'] as String?) ?? '',
        brand: (map['brand'] as String?) ?? '',
        category: (map['category'] as String?) ?? 'Makanan',
        defaultPrice: (map['default_price'] as num?)?.toInt() ?? 0,
        defaultCost: (map['default_cost'] as num?)?.toInt() ?? 0,
        unit: (map['unit'] as String?) ?? 'pcs',
        sku: (map['sku'] as String?) ?? '',
        description: (map['description'] as String?) ?? '',
        imageUrl: (map['image_url'] as String?) ?? '',
      );
}
