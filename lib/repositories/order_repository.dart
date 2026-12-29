import '../models/cart_item.dart';
import '../models/coupon.dart';
import '../models/order_data.dart';
import '../services/firebase_service.dart';

class OrderRepository {
  final db = FirebaseService.instance.db;
  final orders = FirebaseService.instance.db.collection('orders');

  // firestore.rules can check only this many different items in one order
  static const int maxItems = 10;

  // Compares the cart with the prices of the shop, and corrects the cart.
  // Returns true if everything was already right.
  Future<bool> checkPrices(String userId, List<CartItem> items) {
    final cart = db.collection('users').doc(userId).collection('cart');
    return db.runTransaction((transaction) async {
      final list = await transaction.get(db.doc('settings/prices'));
      if (!list.exists) throw 'The shop is not open yet. Please try later';

      bool isRight = true;
      for (final item in items) {
        num? price = list['items'][item.name];
        if (price == null) {
          transaction.delete(cart.doc(item.id)); // not sold any more
          isRight = false;
          continue;
        }
        if (item.extras.isNotEmpty) price += list['extras'];
        if (price != item.price) {
          transaction.update(cart.doc(item.id), {'price': price});
          isRight = false;
        }
      }
      return isRight;
    });
  }

  // Saves the order, empties the cart and marks the coupon as used.
  // A transaction does all or nothing,
  // and it fails without internet, so an order is never sent later by surprise.
  Future<void> placeOrder(OrderData order, {Coupon? coupon}) {
    final cart = db.collection('users').doc(order.userId).collection('cart');
    return db.runTransaction((transaction) async {
      if (coupon != null) {
        // The same customer cannot use a coupon two times
        final used = db.doc('users/${order.userId}/usedCoupons/${coupon.id}');
        if ((await transaction.get(used)).exists) {
          throw 'You have already used this coupon';
        }
        transaction.set(used, {'order': order.code});
      }
      transaction.set(orders.doc(order.code), order.toMap());
      for (final item in order.items) {
        transaction.delete(cart.doc(item.id));
      }
    });
  }

  // All orders (for the admin), or only the orders of one customer.
  Stream<List<OrderData>> watchOrders({String? userId}) {
    final query = userId == null
        ? orders
        : orders.where('userId', isEqualTo: userId);
    return query.snapshots().map((result) {
      final list = [
        for (final doc in result.docs) OrderData.fromMap(doc.id, doc.data()),
      ];
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // newest first
      return list;
    });
  }

  Stream<OrderData> watchOrder(String code) {
    return orders
        .doc(code)
        .snapshots()
        .where((doc) => doc.exists)
        .map((doc) => OrderData.fromMap(doc.id, doc.data()!));
  }

  Future<void> setStatus(String code, String status) {
    return orders.doc(code).update({'status': status});
  }

  Future<void> setPaymentStatus(String code, String status) {
    return orders.doc(code).update({'paymentStatus': status});
  }
}
