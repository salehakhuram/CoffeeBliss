// A code that gives some percent off an order
class Coupon {
  final String code;

  // Different every time a coupon is added, even if the code is the same.
  // So a deleted coupon that is added again works again for everyone.
  final String id;
  final int percent;
  final double minimum; // the smallest subtotal that can use it

  const Coupon({
    required this.code,
    required this.id,
    required this.percent,
    required this.minimum,
  });

  factory Coupon.fromMap(String code, Map<String, dynamic> map) {
    return Coupon(
      code: code,
      id: map['id'],
      percent: map['percent'],
      minimum: (map['minimum'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'percent': percent, 'minimum': minimum};
  }
}
