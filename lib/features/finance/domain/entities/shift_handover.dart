class ShiftHandover {
  const ShiftHandover(
      {required this.id,
      required this.cashierId,
      required this.openingCash,
      required this.expectedCash,
      required this.actualCash,
      required this.difference,
      required this.createdAt});
  final String id;
  final String cashierId;
  final int openingCash;
  final int expectedCash;
  final int actualCash;
  final int difference;
  final DateTime createdAt;
}
