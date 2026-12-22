import '../entities/payable.dart';

abstract interface class PayableRepository {
  Future<void> save(Payable payable);
  Future<void> update(Payable payable);
  Future<List<Payable>> getAll();
  Future<void> addPayment(PayablePayment payment);
  Future<List<PayablePayment>> getPayments(String payableId);
}
