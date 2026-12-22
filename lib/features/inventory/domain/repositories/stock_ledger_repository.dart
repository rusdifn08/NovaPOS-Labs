import '../entities/stock_ledger_entry.dart';

abstract interface class StockLedgerRepository {
  Future<void> record(StockLedgerEntry entry);
  Future<int> getBalance(String productId, {String locationId = 'storefront'});
  Future<List<StockLedgerEntry>> getLedger(String productId,
      {String locationId = 'storefront'});
  Future<List<String>> getLowStockProductIds(
      {int threshold = 5, String locationId = 'storefront'});
}
