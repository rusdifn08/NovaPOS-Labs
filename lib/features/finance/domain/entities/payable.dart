enum PayableStatus { open, overdue, paid }

class Payable {
  const Payable({
    required this.id,
    required this.supplierId,
    this.purchaseOrderId,
    required this.originalAmount,
    required this.remainingAmount,
    required this.dueAt,
    required this.status,
  });

  final String id;
  final String supplierId;
  final String? purchaseOrderId;
  final int originalAmount;
  final int remainingAmount;
  final DateTime dueAt;
  final PayableStatus status;

  Payable copyWith({int? remainingAmount, PayableStatus? status}) => Payable(
        id: id,
        supplierId: supplierId,
        purchaseOrderId: purchaseOrderId,
        originalAmount: originalAmount,
        remainingAmount: remainingAmount ?? this.remainingAmount,
        dueAt: dueAt,
        status: status ?? this.status,
      );
}

class PayablePayment {
  const PayablePayment({
    required this.id,
    required this.payableId,
    required this.amount,
    required this.paymentMethod,
    required this.createdAt,
  });

  final String id;
  final String payableId;
  final int amount;
  final String paymentMethod;
  final DateTime createdAt;
}
