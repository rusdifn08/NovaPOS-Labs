import 'product.dart';

enum PaymentMethod { cash, qris, debit, credit, receivable }

enum TransactionStatus { completed, held, voided, refunded }

class SaleTransaction {
  const SaleTransaction(
      {required this.id,
      required this.cashierId,
      required this.lines,
      required this.subtotal,
      required this.tax,
      required this.serviceCharge,
      required this.total,
      required this.paymentMethod,
      required this.createdAt,
      this.status = TransactionStatus.completed});
  final String id;
  final String cashierId;
  final List<CartLine> lines;
  final int subtotal;
  final int tax;
  final int serviceCharge;
  final int total;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final TransactionStatus status;
}
