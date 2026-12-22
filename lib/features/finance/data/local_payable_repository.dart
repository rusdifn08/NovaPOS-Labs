import '../../../core/database/local_database.dart';
import '../domain/entities/payable.dart';
import '../domain/repositories/payable_repository.dart';

class LocalPayableRepository implements PayableRepository {
  const LocalPayableRepository(this.database);
  final LocalDatabase database;

  Map<String, Object?> _row(Payable payable) => {
        'id': payable.id,
        'supplier_id': payable.supplierId,
        'purchase_order_id': payable.purchaseOrderId,
        'original_amount': payable.originalAmount,
        'remaining_amount': payable.remainingAmount,
        'due_at': payable.dueAt.toIso8601String(),
        'status': payable.status.name,
      };

  @override
  Future<void> save(Payable payable) =>
      database.insert('payables', _row(payable));

  @override
  Future<void> update(Payable payable) =>
      database.update('payables', 'id', payable.id, _row(payable));

  @override
  Future<List<Payable>> getAll() async => (await database.query('payables'))
      .map((row) => Payable(
            id: row['id']! as String,
            supplierId: row['supplier_id']! as String,
            purchaseOrderId: row['purchase_order_id'] as String?,
            originalAmount: row['original_amount']! as int,
            remainingAmount: row['remaining_amount']! as int,
            dueAt: DateTime.parse(row['due_at']! as String),
            status: PayableStatus.values.byName(row['status']! as String),
          ))
      .toList();

  @override
  Future<void> addPayment(PayablePayment payment) =>
      database.insert('payable_payments', {
        'id': payment.id,
        'payable_id': payment.payableId,
        'amount': payment.amount,
        'payment_method': payment.paymentMethod,
        'created_at': payment.createdAt.toIso8601String(),
      });

  @override
  Future<List<PayablePayment>> getPayments(String payableId) async =>
      (await database.query('payable_payments'))
          .where((row) => row['payable_id'] == payableId)
          .map((row) => PayablePayment(
                id: row['id']! as String,
                payableId: payableId,
                amount: row['amount']! as int,
                paymentMethod: row['payment_method']! as String,
                createdAt: DateTime.parse(row['created_at']! as String),
              ))
          .toList();
}
