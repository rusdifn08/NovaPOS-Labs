import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/core/database/local_database.dart';
import 'package:supernova_pos/features/finance/data/local_finance_repository.dart';
import 'package:supernova_pos/features/finance/domain/entities/petty_cash_entry.dart';
import 'package:supernova_pos/features/finance/domain/services/finance_service.dart';

void main() {
  test('records petty cash income and expense', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final service = FinanceService(LocalFinanceRepository(database));

    await service.recordCash(
        type: PettyCashType.income, amount: 100000, description: 'Setoran');
    await service.recordCash(
        type: PettyCashType.expense, amount: 25000, description: 'Bensin');

    final entries = await service.repository.getCashEntries();
    expect(entries, hasLength(2));
    expect(entries.last.amount, 25000);
  });

  test('closes shift and records blind cash difference', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final service = FinanceService(LocalFinanceRepository(database));

    final handover = await service.closeShift(
      cashierId: 'cashier-1',
      openingCash: 100000,
      expectedCash: 750000,
      actualCash: 730000,
    );

    expect(handover.difference, -20000);
    expect((await service.repository.getHandovers()), hasLength(1));
  });

  test('rejects invalid petty cash values', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final service = FinanceService(LocalFinanceRepository(database));

    expect(
      () => service.recordCash(
          type: PettyCashType.expense, amount: 0, description: 'Invalid'),
      throwsArgumentError,
    );
  });
}
