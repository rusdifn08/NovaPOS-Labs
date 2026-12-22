import 'package:flutter_test/flutter_test.dart';
import 'package:supernova_pos/core/database/local_database.dart';
import 'package:supernova_pos/features/inventory/data/repositories/local_stock_ledger_repository.dart';
import 'package:supernova_pos/features/inventory/domain/services/inventory_service.dart';

void main() {
  test('records opening balance and sale in an immutable ledger', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final repository = LocalStockLedgerRepository(database);
    final service = InventoryService(repository);
    await service.seedOpeningBalance(productId: 'p1', quantity: 10);
    await service.recordSale(
        productId: 'p1', quantity: 3, transactionId: 'trx-1');
    expect(await repository.getBalance('p1'), 7);
    expect((await repository.getLedger('p1')).length, 2);
  });

  test('rejects sale beyond available stock', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final service = InventoryService(LocalStockLedgerRepository(database));
    await service.seedOpeningBalance(productId: 'p1', quantity: 2);
    expect(
        () => service.recordSale(
            productId: 'p1', quantity: 3, transactionId: 'trx-1'),
        throwsStateError);
  });

  test('returns low stock products', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final repository = LocalStockLedgerRepository(database);
    final service = InventoryService(repository);
    await service.seedOpeningBalance(productId: 'p1', quantity: 3);
    await service.seedOpeningBalance(productId: 'p2', quantity: 9);
    expect(await repository.getLowStockProductIds(threshold: 5), ['p1']);
  });

  test('supports adjustment and transfer between locations', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final repository = LocalStockLedgerRepository(database);
    final service = InventoryService(repository);
    await service.seedOpeningBalance(
        productId: 'p1', quantity: 10, locationId: 'main');
    await service.adjustStock(
        productId: 'p1', delta: -2, reason: 'waste', locationId: 'main');
    await service.transfer(
        productId: 'p1',
        quantity: 3,
        transferId: 'move-1',
        fromLocationId: 'main',
        toLocationId: 'storefront');
    expect(await repository.getBalance('p1', locationId: 'main'), 5);
    expect(await repository.getBalance('p1', locationId: 'storefront'), 3);
  });

  test('rejects a transfer when source stock is insufficient', () async {
    final database = InMemoryLocalDatabase();
    await database.initialize();
    final service = InventoryService(LocalStockLedgerRepository(database));
    await service.seedOpeningBalance(
        productId: 'p1', quantity: 1, locationId: 'main');
    expect(
        () => service.transfer(
            productId: 'p1',
            quantity: 2,
            transferId: 'move-1',
            fromLocationId: 'main',
            toLocationId: 'storefront'),
        throwsStateError);
  });
}
