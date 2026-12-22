import '../../../core/database/local_database.dart';
import '../domain/entities/petty_cash_entry.dart';
import '../domain/entities/shift_handover.dart';
import '../domain/repositories/finance_repository.dart';

class LocalFinanceRepository implements FinanceRepository {
  const LocalFinanceRepository(this.database);
  final LocalDatabase database;
  @override
  Future<void> addCashEntry(PettyCashEntry entry) =>
      database.insert('petty_cash_entries', {
        'id': entry.id,
        'type': entry.type.name,
        'amount': entry.amount,
        'description': entry.description,
        'created_at': entry.createdAt.toIso8601String()
      });
  @override
  Future<List<PettyCashEntry>> getCashEntries() async =>
      (await database.query('petty_cash_entries'))
          .map((row) => PettyCashEntry(
              id: row['id']! as String,
              type: PettyCashType.values.byName(row['type']! as String),
              amount: row['amount']! as int,
              description: row['description']! as String,
              createdAt: DateTime.parse(row['created_at']! as String)))
          .toList();
  @override
  Future<void> saveHandover(ShiftHandover h) =>
      database.insert('shift_handovers', {
        'id': h.id,
        'cashier_id': h.cashierId,
        'opening_cash': h.openingCash,
        'expected_cash': h.expectedCash,
        'actual_cash': h.actualCash,
        'difference': h.difference,
        'created_at': h.createdAt.toIso8601String()
      });
  @override
  Future<List<ShiftHandover>> getHandovers() async =>
      (await database.query('shift_handovers'))
          .map((row) => ShiftHandover(
              id: row['id']! as String,
              cashierId: row['cashier_id']! as String,
              openingCash: row['opening_cash']! as int,
              expectedCash: row['expected_cash']! as int,
              actualCash: row['actual_cash']! as int,
              difference: row['difference']! as int,
              createdAt: DateTime.parse(row['created_at']! as String)))
          .toList();
}
