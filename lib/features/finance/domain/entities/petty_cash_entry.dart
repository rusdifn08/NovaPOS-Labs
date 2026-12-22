enum PettyCashType { income, expense }

class PettyCashEntry {
  const PettyCashEntry(
      {required this.id,
      required this.type,
      required this.amount,
      required this.description,
      required this.createdAt});
  final String id;
  final PettyCashType type;
  final int amount;
  final String description;
  final DateTime createdAt;
}
