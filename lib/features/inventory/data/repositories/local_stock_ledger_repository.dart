import '../../../../core/database/local_database.dart';
import '../../domain/entities/stock_ledger_entry.dart';
import '../../domain/repositories/stock_ledger_repository.dart';

class LocalStockLedgerRepository implements StockLedgerRepository {
  LocalStockLedgerRepository(this.database);
  final LocalDatabase database;

  @override
  Future<void> record(StockLedgerEntry entry) =>
      database.insert('stock_ledgers', {
        'id': entry.id,
        'product_id': entry.productId,
        'location_id': entry.locationId,
        'quantity_delta': entry.quantityDelta,
        'reason': entry.reason.name,
        'reference_id': entry.referenceId,
        'created_at': entry.createdAt.toIso8601String(),
      });

  Future<List<Map<String, Object?>>> _rows(
          String productId, String locationId) async =>
      (await database.query('stock_ledgers'))
          .where((row) =>
              row['product_id'] == productId &&
              row['location_id'] == locationId)
          .toList();

  @override
  Future<int> getBalance(String productId,
      {String locationId = 'storefront'}) async {
    final rows = await _rows(productId, locationId);
    return rows.fold<int>(
        0, (sum, row) => sum + (row['quantity_delta']! as int));
  }

  @override
  Future<List<StockLedgerEntry>> getLedger(String productId,
          {String locationId = 'storefront'}) async =>
      (await _rows(productId, locationId))
          .map((row) => StockLedgerEntry(
                id: row['id']! as String,
                productId: productId,
                locationId: locationId,
                quantityDelta: row['quantity_delta']! as int,
                reason:
                    StockMovementReason.values.byName(row['reason']! as String),
                referenceId: row['reference_id'] as String?,
                createdAt: DateTime.parse(row['created_at']! as String),
              ))
          .toList();

  @override
  Future<List<String>> getLowStockProductIds(
      {int threshold = 5, String locationId = 'storefront'}) async {
    final rows = await database.query('stock_ledgers');
    final balances = <String, int>{};
    for (final row in rows.where((row) => row['location_id'] == locationId)) {
      final id = row['product_id']! as String;
      balances[id] = (balances[id] ?? 0) + (row['quantity_delta']! as int);
    }
    return balances.entries
        .where((entry) => entry.value <= threshold)
        .map((entry) => entry.key)
        .toList();
  }
}
