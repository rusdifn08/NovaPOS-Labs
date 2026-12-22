import '../entities/transaction.dart';

class PaymentResult {
  const PaymentResult(
      {required this.method, required this.paidAmount, required this.change});
  final PaymentMethod method;
  final int paidAmount;
  final int change;
}

class PaymentCalculator {
  const PaymentCalculator._();

  static PaymentResult calculate(
      {required PaymentMethod method,
      required int total,
      required int paidAmount}) {
    if (total <= 0)
      throw ArgumentError.value(total, 'total', 'must be greater than zero');
    if (method == PaymentMethod.cash && paidAmount < total) {
      throw StateError('Nominal tunai kurang dari total transaksi');
    }
    final effectivePaid = method == PaymentMethod.cash ? paidAmount : total;
    return PaymentResult(
        method: method,
        paidAmount: effectivePaid,
        change: effectivePaid - total);
  }
}
