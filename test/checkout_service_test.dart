import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/core/database/local_database.dart';
import 'package:supernova_pos/features/pos/data/repositories/local_transaction_repository.dart';
import 'package:supernova_pos/features/pos/domain/entities/product.dart';
import 'package:supernova_pos/features/pos/domain/entities/transaction.dart';
import 'package:supernova_pos/features/pos/domain/services/cart_calculator.dart';
import 'package:supernova_pos/features/pos/domain/services/checkout_service.dart';

void main() {
  test('initializes schema and persists completed transaction', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final repository = LocalTransactionRepository(database);
    const product = Product(
        id: 'p1', name: 'Test', category: 'Makanan', price: 10000, stock: 5);
    const line = CartLine(product: product, quantity: 2);
    final totals = const CartCalculator(taxRate: .11).calculate([line]);
    final result = await CheckoutService(repository).complete(
        cashierId: 'cashier-1',
        lines: [line],
        totals: totals,
        paymentMethod: PaymentMethod.cash);
    final recent = await repository.getRecent();
    expect(result.total, 22200);
    expect(recent.single.id, result.id);
    expect((await database.query('transaction_items')).single['quantity'], 2);
  });

  test('rejects empty checkout', () async {
    final repository = LocalTransactionRepository(InMemoryLocalDatabase());
    expect(
        () => CheckoutService(repository).complete(
            cashierId: 'c1',
            lines: const [],
            totals: const CartTotals(
                subtotal: 0, tax: 0, serviceCharge: 0, total: 0)),
        throwsStateError);
  });
}
