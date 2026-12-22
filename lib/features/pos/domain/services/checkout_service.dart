import '../entities/product.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../../../inventory/domain/services/inventory_service.dart';

class CheckoutService {
  const CheckoutService(this.repository, {this.inventoryService});
  final TransactionRepository repository;
  final InventoryService? inventoryService;

  Future<SaleTransaction> complete(
      {required String cashierId,
      required List<CartLine> lines,
      required CartTotals totals,
      PaymentMethod paymentMethod = PaymentMethod.cash}) async {
    if (lines.isEmpty) throw StateError('Cannot checkout an empty cart');
    final transaction = SaleTransaction(
      id: 'TRX-${DateTime.now().microsecondsSinceEpoch}',
      cashierId: cashierId,
      lines: List.unmodifiable(lines),
      subtotal: totals.subtotal,
      tax: totals.tax,
      serviceCharge: totals.serviceCharge,
      total: totals.total,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
    );
    if (inventoryService != null) {
      await inventoryService!.validateSaleLines(
        lines.map(
            (line) => (productId: line.product.id, quantity: line.quantity)),
      );
      for (final line in lines) {
        await inventoryService!.recordSale(
          productId: line.product.id,
          quantity: line.quantity,
          transactionId: transaction.id,
        );
      }
    }
    await repository.save(transaction);
    return transaction;
  }
}
