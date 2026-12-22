import '../entities/product.dart';

class CartCalculator {
  const CartCalculator({this.taxRate = 0.11, this.serviceChargeRate = 0.0});
  final double taxRate;
  final double serviceChargeRate;

  CartTotals calculate(Iterable<CartLine> lines) {
    final subtotal = lines.fold<int>(0, (sum, line) => sum + line.subtotal);
    final tax = (subtotal * taxRate).round();
    final service = (subtotal * serviceChargeRate).round();
    return CartTotals(
        subtotal: subtotal,
        tax: tax,
        serviceCharge: service,
        total: subtotal + tax + service);
  }
}
