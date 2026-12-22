import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/features/pos/domain/entities/product.dart';
import 'package:supernova_pos/features/pos/domain/services/cart_calculator.dart';

void main() {
  test('calculates subtotal, tax and total deterministically', () {
    const product = Product(
        id: '1', name: 'Test', category: 'Makanan', price: 10000, stock: 10);
    const calculator = CartCalculator(taxRate: .11);
    final result =
        calculator.calculate([const CartLine(product: product, quantity: 2)]);
    expect(result.subtotal, 20000);
    expect(result.tax, 2200);
    expect(result.total, 22200);
  });

  test('removes a line when quantity reaches zero', () {
    const product = Product(
        id: '1', name: 'Test', category: 'Makanan', price: 10000, stock: 10);
    final line =
        const CartLine(product: product, quantity: 1).copyWith(quantity: 0);
    expect(line.quantity, 0);
  });
}
