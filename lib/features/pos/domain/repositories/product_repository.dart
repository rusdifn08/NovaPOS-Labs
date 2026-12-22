import '../entities/product.dart';

abstract interface class ProductRepository {
  Future<List<Product>> getProducts();
  Future<void> addProduct(Product product);
  Future<Product?> findByBarcode(String barcode);
}
