import '../models/coupon.dart';
import '../services/firebase_service.dart';

// The coupons are saved at coupons/(code). A coupon that a customer has used
// is also saved at users/(user id)/usedCoupons/(id of the coupon).
class CouponRepository {
  final db = FirebaseService.instance.db;
  final coupons = FirebaseService.instance.db.collection('coupons');

  Stream<List<Coupon>> watchCoupons() {
    return coupons.snapshots().map((result) {
      return [
        for (final doc in result.docs) Coupon.fromMap(doc.id, doc.data()),
      ];
    });
  }

  Future<void> add(Coupon coupon) {
    final doc = coupons.doc(coupon.code);
    return db.runTransaction((transaction) async {
      if ((await transaction.get(doc)).exists) {
        throw 'There is already a coupon with this code';
      }
      transaction.set(doc, coupon.toMap());
    });
  }

  Future<void> delete(String code) => coupons.doc(code).delete();

  // Gives the coupon, or a message if this customer cannot use it
  Future<Coupon> find(String userId, String code) async {
    final doc = await coupons.doc(code).get();
    if (!doc.exists) throw 'This coupon is not valid';
    final coupon = Coupon.fromMap(doc.id, doc.data()!);
    final used = await db.doc('users/$userId/usedCoupons/${coupon.id}').get();
    if (used.exists) throw 'You have already used this coupon';
    return coupon;
  }
}
