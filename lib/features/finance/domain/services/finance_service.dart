import '../entities/petty_cash_entry.dart';
import '../entities/shift_handover.dart';
import '../repositories/finance_repository.dart';

class FinanceService {
  const FinanceService(this.repository);
  final FinanceRepository repository;
  Future<void> recordCash(
      {required PettyCashType type,
      required int amount,
      required String description}) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount');
    if (description.trim().isEmpty)
      throw ArgumentError.value(description, 'description');
    await repository.addCashEntry(PettyCashEntry(
        id: 'CASH-${DateTime.now().microsecondsSinceEpoch}',
        type: type,
        amount: amount,
        description: description.trim(),
        createdAt: DateTime.now()));
  }

  Future<ShiftHandover> closeShift(
      {required String cashierId,
      required int openingCash,
      required int expectedCash,
      required int actualCash}) async {
    if ([openingCash, expectedCash, actualCash].any((value) => value < 0))
      throw ArgumentError('Cash values cannot be negative');
    final handover = ShiftHandover(
        id: 'SHIFT-${DateTime.now().microsecondsSinceEpoch}',
        cashierId: cashierId,
        openingCash: openingCash,
        expectedCash: expectedCash,
        actualCash: actualCash,
        difference: actualCash - expectedCash,
        createdAt: DateTime.now());
    await repository.saveHandover(handover);
    return handover;
  }
}
