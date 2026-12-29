import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_item.dart';

// The first orders were saved in dollars. They are shown as 1 dollar = 100 Rs.
const double dollarRate = 100;

class OrderStatus {
  static const String pending = 'Pending';
  static const String preparing = 'Preparing';
  static const String onTheWay = 'On the way';
  static const String delivered = 'Delivered';
  static const String cancelled = 'Cancelled';

  static const List<String> all = [
    pending,
    preparing,
    onTheWay,
    delivered,
    cancelled,
  ];
}

class PaymentStatus {
  static const String waiting = 'Waiting for check'; // bank transfer
  static const String notCharged = 'Not charged'; // card
  static const String paid = 'Paid';
  static const String rejected = 'Payment rejected';
}

class OrderData {
  final String code; // the order ID that the customer sees
  final String userId;
  final String customerName;
  final String phone;
  final String email;
  final String address;
  final String paymentMethod;
  final String paymentStatus;
  final String paymentReference;
  final String paymentScreenshot; // photo as text (base64)
  final double subtotal;
  final double tax;
  final double discount;
  final double delivery;
  final String coupon; // the code, or empty
  final double total;
  final String status;
  final DateTime createdAt;
  final List<CartItem> items;

  OrderData({
    required this.code,
    required this.userId,
    required this.customerName,
    required this.phone,
    required this.email,
    required this.address,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.paymentReference,
    this.paymentScreenshot = '',
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.delivery,
    this.coupon = '',
    required this.total,
    this.status = OrderStatus.pending,
    required this.createdAt,
    required this.items,
  });

  // The customer can cancel in the first 5 minutes, before it is prepared
  bool get canCancel {
    return status == OrderStatus.pending &&
        DateTime.now().difference(createdAt).inMinutes < 5;
  }

  // The admin must look at the payment screenshot
  bool get needsPaymentCheck {
    return paymentStatus == PaymentStatus.waiting &&
        status != OrderStatus.cancelled;
  }

  // 2026-12-23 14:05
  String get dateText => createdAt.toString().substring(0, 16);

  factory OrderData.fromMap(String code, Map<String, dynamic> map) {
    double rate = map['currency'] == 'PKR' ? 1 : dollarRate;
    double number(String key) => (map[key] as num).toDouble() * rate;

    // The time is empty for a moment, until the server saves it
    Timestamp? time = map['createdAt'];

    return OrderData(
      code: code,
      userId: map['userId'],
      customerName: map['customerName'],
      phone: map['phone'],
      email: map['email'],
      address: map['address'],
      // Old card orders were saved with other words
      paymentMethod: map['paymentMethod'] == 'Card (demo)'
          ? 'Card'
          : map['paymentMethod'],
      paymentStatus: map['paymentStatus'] == 'Demo, not charged'
          ? PaymentStatus.notCharged
          : map['paymentStatus'],
      paymentReference: map['paymentReference'],
      paymentScreenshot: map['paymentScreenshot'] ?? '',
      subtotal: number('subtotal'),
      tax: number('tax'),
      discount: number('discount'),
      // Orders from before the delivery charge do not have it
      delivery: map['delivery'] == null ? 0 : number('delivery'),
      coupon: map['coupon'] ?? '',
      total: number('total'),
      status: map['status'],
      createdAt: time?.toDate() ?? DateTime.now(),
      items: [
        for (final item in map['items'])
          CartItem.fromMap({...item, 'price': item['price'] * rate}),
      ],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'customerName': customerName,
      'phone': phone,
      'email': email,
      'address': address,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'paymentReference': paymentReference,
      'paymentScreenshot': paymentScreenshot,
      'currency': 'PKR',
      'subtotal': subtotal,
      'tax': tax,
      'discount': discount,
      'delivery': delivery,
      'coupon': coupon,
      'total': total,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(), // time of the server
      'items': [for (final item in items) item.toMap()],
    };
  }
}
