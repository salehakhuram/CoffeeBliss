import 'coupon.dart';

// Works out the tax, the discount, the delivery and the final price of an order.
// firestore.rules checks the same numbers, so change them there too.
class OrderTotals {
  static const double taxRate = 0.05; // 5% tax
  static const double deliveryCharge = 150; // the same for every order

  final double subtotal;
  final double tax;
  final double discount;
  final double delivery;
  final double total;

  OrderTotals._(
    this.subtotal,
    this.tax,
    this.discount,
    this.delivery,
    this.total,
  );

  factory OrderTotals.calculate(double subtotal, {Coupon? coupon}) {
    double tax = (subtotal * taxRate).roundToDouble(); // whole rupees
    double full = subtotal + tax;
    double discount = 0;
    if (coupon != null && subtotal >= coupon.minimum) {
      discount = (full * coupon.percent / 100).roundToDouble();
    }
    // The coupon gives nothing off the delivery
    return OrderTotals._(
      subtotal,
      tax,
      discount,
      deliveryCharge,
      full - discount + deliveryCharge,
    );
  }
}
