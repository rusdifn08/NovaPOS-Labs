import '../entities/debt.dart';
import '../repositories/debt_repository.dart';

class DebtService {
  const DebtService(this.repository);
  final DebtRepository repository;

  Future<Debt> createDebt(
      {required String customerId,
      String? transactionId,
      required int amount,
      required DateTime dueAt}) async {
    if (customerId.trim().isEmpty)
      throw ArgumentError.value(customerId, 'customerId');
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    final debt = Debt(
        id: 'DEBT-${DateTime.now().microsecondsSinceEpoch}',
        customerId: customerId.trim(),
        transactionId: transactionId,
        originalAmount: amount,
        remainingAmount: amount,
        dueAt: dueAt,
        status: dueAt.isBefore(DateTime.now())
            ? DebtStatus.overdue
            : DebtStatus.open);
    await repository.save(debt);
    return debt;
  }

  Future<Debt> pay(
      {required Debt debt,
      required int amount,
      String paymentMethod = 'cash'}) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    if (amount > debt.remainingAmount)
      throw StateError('Pembayaran melebihi sisa piutang');
    final remaining = debt.remainingAmount - amount;
    final updated = debt.copyWith(
        remainingAmount: remaining,
        status: remaining == 0
            ? DebtStatus.paid
            : (debt.dueAt.isBefore(DateTime.now())
                ? DebtStatus.overdue
                : DebtStatus.open));
    await repository.addPayment(DebtPayment(
        id: 'PAY-${DateTime.now().microsecondsSinceEpoch}',
        debtId: debt.id,
        amount: amount,
        paymentMethod: paymentMethod,
        createdAt: DateTime.now()));
    await repository.update(updated);
    return updated;
  }

  Future<List<Debt>> getOpenDebts() async => (await repository.getAll())
      .where((debt) => debt.remainingAmount > 0)
      .map((debt) => debt.dueAt.isBefore(DateTime.now()) &&
              debt.status != DebtStatus.overdue
          ? debt.copyWith(status: DebtStatus.overdue)
          : debt)
      .toList();
}
