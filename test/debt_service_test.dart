import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/core/database/local_database.dart';
import 'package:supernova_pos/features/finance/data/local_debt_repository.dart';
import 'package:supernova_pos/features/finance/domain/services/debt_service.dart';

void main() {
  test('creates debt and supports installment payment', () async {
    final db = InMemoryLocalDatabase();
    await db.initialize();
    final service = DebtService(LocalDebtRepository(db));
    final debt = await service.createDebt(
        customerId: 'Budi',
        amount: 100000,
        dueAt: DateTime.now().add(const Duration(days: 30)));
    final updated = await service.pay(debt: debt, amount: 40000);
    expect(updated.remainingAmount, 60000);
    expect((await service.getOpenDebts()).single.remainingAmount, 60000);
  });

  test('rejects installment larger than debt', () async {
    final db = InMemoryLocalDatabase();
    await db.initialize();
    final service = DebtService(LocalDebtRepository(db));
    final debt = await service.createDebt(
        customerId: 'Budi', amount: 100000, dueAt: DateTime.now());
    expect(() => service.pay(debt: debt, amount: 100001), throwsStateError);
  });
}
