import '../entities/stock_ledger_entry.dart';
import '../repositories/stock_ledger_repository.dart';

class InventoryService {
  const InventoryService(this.repository);
  final StockLedgerRepository repository;

  Future<void> seedOpeningBalance(
      {required String productId,
      required int quantity,
      String locationId = 'storefront'}) async {
    if (quantity < 0) throw ArgumentError.value(quantity, 'quantity');
    if (await repository
        .getLedger(productId, locationId: locationId)
        .then((items) => items.isNotEmpty)) return;
    await repository.record(StockLedgerEntry(
      id: 'OPEN-${productId}-${DateTime.now().microsecondsSinceEpoch}',
      productId: productId,
      locationId: locationId,
      quantityDelta: quantity,
      reason: StockMovementReason.openingBalance,
      createdAt: DateTime.now(),
    ));
  }

  Future<void> validateSaleLines(
      Iterable<({String productId, int quantity})> lines,
      {String locationId = 'storefront'}) async {
    final quantities = <String, int>{};
    for (final line in lines) {
      if (line.quantity <= 0) {
        throw ArgumentError.value(line.quantity, 'quantity');
      }
      quantities[line.productId] =
          (quantities[line.productId] ?? 0) + line.quantity;
    }
    for (final entry in quantities.entries) {
      final balance =
          await repository.getBalance(entry.key, locationId: locationId);
      if (balance < entry.value) {
        throw StateError('Stok produk ${entry.key} tidak mencukupi');
      }
    }
  }

  Future<void> recordSale(
      {required String productId,
      required int quantity,
      required String transactionId,
      String locationId = 'storefront'}) async {
    await validateSaleLines([(productId: productId, quantity: quantity)],
        locationId: locationId);
    await repository.record(StockLedgerEntry(
      id: 'SALE-$transactionId-$productId',
      productId: productId,
      locationId: locationId,
      quantityDelta: -quantity,
      reason: StockMovementReason.sale,
      referenceId: transactionId,
      createdAt: DateTime.now(),
    ));
  }

  Future<void> adjustStock(
      {required String productId,
      required int delta,
      required String reason,
      String locationId = 'storefront'}) async {
    if (delta == 0) throw ArgumentError.value(delta, 'delta');
    if (delta < 0)
      await validateSaleLines([(productId: productId, quantity: -delta)],
          locationId: locationId);
    await repository.record(StockLedgerEntry(
      id: 'ADJ-${productId}-${DateTime.now().microsecondsSinceEpoch}',
      productId: productId,
      locationId: locationId,
      quantityDelta: delta,
      reason: StockMovementReason.adjustment,
      referenceId: reason,
      createdAt: DateTime.now(),
    ));
  }

  Future<void> transfer(
      {required String productId,
      required int quantity,
      required String transferId,
      required String fromLocationId,
      required String toLocationId}) async {
    if (fromLocationId == toLocationId)
      throw ArgumentError('Source and destination must differ');
    await validateSaleLines([(productId: productId, quantity: quantity)],
        locationId: fromLocationId);
    final now = DateTime.now();
    await repository.record(StockLedgerEntry(
      id: 'TRANSFER-OUT-$transferId',
      productId: productId,
      locationId: fromLocationId,
      quantityDelta: -quantity,
      reason: StockMovementReason.transferOut,
      referenceId: transferId,
      createdAt: now,
    ));
    await repository.record(StockLedgerEntry(
      id: 'TRANSFER-IN-$transferId',
      productId: productId,
      locationId: toLocationId,
      quantityDelta: quantity,
      reason: StockMovementReason.transferIn,
      referenceId: transferId,
      createdAt: now,
    ));
  }
}
