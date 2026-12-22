import '../../../../core/database/local_database.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

class LocalTransactionRepository implements TransactionRepository {
  LocalTransactionRepository(this.database);
  final LocalDatabase database;

  @override
  Future<void> save(SaleTransaction transaction) async {
    await database.insert('transactions', {
      'id': transaction.id,
      'cashier_id': transaction.cashierId,
      'status': transaction.status.name,
      'subtotal': transaction.subtotal,
      'tax': transaction.tax,
      'service_charge': transaction.serviceCharge,
      'total': transaction.total,
      'payment_method': transaction.paymentMethod.name,
      'created_at': transaction.createdAt.toIso8601String(),
    });
    for (var index = 0; index < transaction.lines.length; index++) {
      final line = transaction.lines[index];
      await database.insert('transaction_items', {
        'id': '${transaction.id}-$index',
        'transaction_id': transaction.id,
        'product_id': line.product.id,
        'quantity': line.quantity,
        'unit_price': line.product.price,
        'line_total': line.subtotal,
        'modifier_json': '{}',
      });
    }
  }

  @override
  Future<List<SaleTransaction>> getRecent({int limit = 20}) async {
    final rows = await database.query('transactions');
    return rows.reversed
        .take(limit)
        .map((row) => SaleTransaction(
              id: row['id']! as String,
              cashierId: row['cashier_id']! as String,
              lines: const <CartLine>[],
              subtotal: row['subtotal']! as int,
              tax: row['tax']! as int,
              serviceCharge: row['service_charge']! as int,
              total: row['total']! as int,
              paymentMethod:
                  PaymentMethod.values.byName(row['payment_method']! as String),
              createdAt: DateTime.parse(row['created_at']! as String),
              status: TransactionStatus.values.byName(row['status']! as String),
            ))
        .toList();
  }
}
