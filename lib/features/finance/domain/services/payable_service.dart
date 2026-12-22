import '../entities/payable.dart';
import '../repositories/payable_repository.dart';

class PayableService {
  const PayableService(this.repository);
  final PayableRepository repository;

  Future<Payable> createPayable({
    required String supplierId,
    String? purchaseOrderId,
    required int amount,
    required DateTime dueAt,
  }) async {
    if (supplierId.trim().isEmpty) {
      throw ArgumentError.value(supplierId, 'supplierId');
    }
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    final payable = Payable(
      id: 'PAYABLE-${DateTime.now().microsecondsSinceEpoch}',
      supplierId: supplierId.trim(),
      purchaseOrderId: purchaseOrderId,
      originalAmount: amount,
      remainingAmount: amount,
      dueAt: dueAt,
      status: dueAt.isBefore(DateTime.now())
          ? PayableStatus.overdue
          : PayableStatus.open,
    );
    await repository.save(payable);
    return payable;
  }

  Future<Payable> pay({
    required Payable payable,
    required int amount,
    String paymentMethod = 'cash',
  }) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    if (amount > payable.remainingAmount) {
      throw StateError('Pembayaran melebihi sisa hutang');
    }
    final remaining = payable.remainingAmount - amount;
    final updated = payable.copyWith(
      remainingAmount: remaining,
      status: remaining == 0
          ? PayableStatus.paid
          : payable.dueAt.isBefore(DateTime.now())
              ? PayableStatus.overdue
              : PayableStatus.open,
    );
    await repository.addPayment(PayablePayment(
      id: 'PAYMENT-${DateTime.now().microsecondsSinceEpoch}',
      payableId: payable.id,
      amount: amount,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
    ));
    await repository.update(updated);
    return updated;
  }

  Future<List<Payable>> getOpenPayables() async => (await repository.getAll())
      .where((payable) => payable.remainingAmount > 0)
      .map((payable) => payable.dueAt.isBefore(DateTime.now()) &&
              payable.status != PayableStatus.overdue
          ? payable.copyWith(status: PayableStatus.overdue)
          : payable)
      .toList();
}
