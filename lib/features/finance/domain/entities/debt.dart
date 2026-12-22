enum DebtStatus { open, overdue, paid }

class Debt {
  const Debt(
      {required this.id,
      required this.customerId,
      this.transactionId,
      required this.originalAmount,
      required this.remainingAmount,
      required this.dueAt,
      required this.status});
  final String id;
  final String customerId;
  final String? transactionId;
  final int originalAmount;
  final int remainingAmount;
  final DateTime dueAt;
  final DebtStatus status;

  Debt copyWith({int? remainingAmount, DebtStatus? status}) => Debt(
      id: id,
      customerId: customerId,
      transactionId: transactionId,
      originalAmount: originalAmount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      dueAt: dueAt,
      status: status ?? this.status);
}

class DebtPayment {
  const DebtPayment(
      {required this.id,
      required this.debtId,
      required this.amount,
      required this.paymentMethod,
      required this.createdAt});
  final String id;
  final String debtId;
  final int amount;
  final String paymentMethod;
  final DateTime createdAt;
}
