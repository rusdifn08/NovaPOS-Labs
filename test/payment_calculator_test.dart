import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/features/pos/domain/entities/transaction.dart';
import 'package:supernova_pos/features/pos/domain/services/payment_calculator.dart';

void main() {
  test('calculates cash change', () {
    final result = PaymentCalculator.calculate(
        method: PaymentMethod.cash, total: 22200, paidAmount: 25000);
    expect(result.paidAmount, 25000);
    expect(result.change, 2800);
  });

  test('rejects insufficient cash', () {
    expect(
        () => PaymentCalculator.calculate(
            method: PaymentMethod.cash, total: 22200, paidAmount: 20000),
        throwsStateError);
  });

  test('non-cash payment uses exact total', () {
    final result = PaymentCalculator.calculate(
        method: PaymentMethod.qris, total: 22200, paidAmount: 0);
    expect(result.paidAmount, 22200);
    expect(result.change, 0);
  });
}
