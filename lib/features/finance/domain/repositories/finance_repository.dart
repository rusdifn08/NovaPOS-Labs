import '../entities/petty_cash_entry.dart';
import '../entities/shift_handover.dart';

abstract interface class FinanceRepository {
  Future<List<PettyCashEntry>> getCashEntries();
  Future<void> addCashEntry(PettyCashEntry entry);
  Future<void> saveHandover(ShiftHandover handover);
  Future<List<ShiftHandover>> getHandovers();
}
