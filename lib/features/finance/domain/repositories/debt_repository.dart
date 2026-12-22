import '../entities/debt.dart';

abstract interface class DebtRepository {
  Future<void> save(Debt debt);
  Future<void> update(Debt debt);
  Future<List<Debt>> getAll();
  Future<void> addPayment(DebtPayment payment);
  Future<List<DebtPayment>> getPayments(String debtId);
}
