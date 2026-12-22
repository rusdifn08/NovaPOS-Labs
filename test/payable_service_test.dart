import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/core/database/local_database.dart';
import 'package:supernova_pos/features/finance/data/local_payable_repository.dart';
import 'package:supernova_pos/features/finance/domain/services/payable_service.dart';

void main() {
  test('creates payable and supports partial payment', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final service = PayableService(LocalPayableRepository(database));
    final payable = await service.createPayable(
      supplierId: 'Supplier A',
      amount: 250000,
      dueAt: DateTime.now().add(const Duration(days: 30)),
    );
    final updated = await service.pay(payable: payable, amount: 100000);
    expect(updated.remainingAmount, 150000);
    expect((await service.getOpenPayables()).single.remainingAmount, 150000);
  });

  test('rejects payment above remaining payable balance', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final service = PayableService(LocalPayableRepository(database));
    final payable = await service.createPayable(
      supplierId: 'Supplier A',
      amount: 250000,
      dueAt: DateTime.now(),
    );
    expect(
      () => service.pay(payable: payable, amount: 250001),
      throwsStateError,
    );
  });
}
