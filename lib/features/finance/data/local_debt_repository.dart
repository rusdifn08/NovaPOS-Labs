import '../../../core/database/local_database.dart';
import '../domain/entities/debt.dart';
import '../domain/repositories/debt_repository.dart';

class LocalDebtRepository implements DebtRepository {
  const LocalDebtRepository(this.database);
  final LocalDatabase database;

  @override
  Future<void> save(Debt debt) => database.insert('debts', _debtRow(debt));

  @override
  Future<void> update(Debt debt) async {
    await database.update('debts', 'id', debt.id, _debtRow(debt));
  }

  Map<String, Object?> _debtRow(Debt debt) => {
        'id': debt.id,
        'customer_id': debt.customerId,
        'transaction_id': debt.transactionId,
        'original_amount': debt.originalAmount,
        'remaining_amount': debt.remainingAmount,
        'due_at': debt.dueAt.toIso8601String(),
        'status': debt.status.name,
      };

  @override
  Future<List<Debt>> getAll() async => (await database.query('debts'))
      .map((row) => Debt(
            id: row['id']! as String,
            customerId: row['customer_id']! as String,
            transactionId: row['transaction_id'] as String?,
            originalAmount: row['original_amount']! as int,
            remainingAmount: row['remaining_amount']! as int,
            dueAt: DateTime.parse(row['due_at']! as String),
            status: DebtStatus.values.byName(row['status']! as String),
          ))
      .toList();

  @override
  Future<void> addPayment(DebtPayment payment) =>
      database.insert('debt_payments', {
        'id': payment.id,
        'debt_id': payment.debtId,
        'amount': payment.amount,
        'payment_method': payment.paymentMethod,
        'created_at': payment.createdAt.toIso8601String(),
      });

  @override
  Future<List<DebtPayment>> getPayments(String debtId) async =>
      (await database.query('debt_payments'))
          .where((row) => row['debt_id'] == debtId)
          .map((row) => DebtPayment(
                id: row['id']! as String,
                debtId: debtId,
                amount: row['amount']! as int,
                paymentMethod: row['payment_method']! as String,
                createdAt: DateTime.parse(row['created_at']! as String),
              ))
          .toList();
}
