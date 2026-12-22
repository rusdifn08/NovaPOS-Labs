import '../entities/transaction.dart';

abstract interface class TransactionRepository {
  Future<void> save(SaleTransaction transaction);
  Future<List<SaleTransaction>> getRecent({int limit = 20});
}
