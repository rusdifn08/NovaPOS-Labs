enum ProductType { item, service, package }

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    this.type = ProductType.item,
    this.sku = '',
    this.barcode = '',
    this.brand = '',
    this.unit = 'pcs',
    this.imageUrl = '',
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final int stock;
  final ProductType type;
  final String sku;
  final String barcode;
  final String brand;
  final String unit;
  final String imageUrl;

  Product copyWith({
    String? id,
    String? name,
    String? category,
    int? price,
    int? stock,
    ProductType? type,
    String? sku,
    String? barcode,
    String? brand,
    String? unit,
    String? imageUrl,
  }) =>
      Product(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        price: price ?? this.price,
        stock: stock ?? this.stock,
        type: type ?? this.type,
        sku: sku ?? this.sku,
        barcode: barcode ?? this.barcode,
        brand: brand ?? this.brand,
        unit: unit ?? this.unit,
        imageUrl: imageUrl ?? this.imageUrl,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'stock': stock,
        'type': type.name,
        'sku': sku,
        'barcode': barcode,
        'brand': brand,
        'unit': unit,
        'image_url': imageUrl,
      };

  factory Product.fromMap(Map<String, Object?> map) => Product(
        id: map['id'] as String,
        name: map['name'] as String,
        category: map['category'] as String,
        price: (map['price'] as num).toInt(),
        stock: (map['stock'] as num).toInt(),
        type: ProductType.values.firstWhere(
          (t) => t.name == map['type'],
          orElse: () => ProductType.item,
        ),
        sku: (map['sku'] as String?) ?? '',
        barcode: (map['barcode'] as String?) ?? '',
        brand: (map['brand'] as String?) ?? '',
        unit: (map['unit'] as String?) ?? 'pcs',
        imageUrl: (map['image_url'] as String?) ?? '',
      );
}

class CartLine {
  const CartLine({required this.product, required this.quantity});
  final Product product;
  final int quantity;
  int get subtotal => product.price * quantity;
  CartLine copyWith({int? quantity}) =>
      CartLine(product: product, quantity: quantity ?? this.quantity);
}

class CartTotals {
  const CartTotals(
      {required this.subtotal,
      required this.tax,
      required this.serviceCharge,
      required this.total});
  final int subtotal;
  final int tax;
  final int serviceCharge;
  final int total;
}
