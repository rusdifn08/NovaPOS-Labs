enum StockMovementReason {
  openingBalance,
  purchase,
  sale,
  customerReturn,
  adjustment,
  waste,
  transferIn,
  transferOut
}

class StockLedgerEntry {
  const StockLedgerEntry(
      {required this.id,
      required this.productId,
      required this.locationId,
      required this.quantityDelta,
      required this.reason,
      required this.createdAt,
      this.referenceId});
  final String id;
  final String productId;
  final String locationId;
  final int quantityDelta;
  final StockMovementReason reason;
  final DateTime createdAt;
  final String? referenceId;
}
