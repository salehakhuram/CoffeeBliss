import '../models/shop_details.dart';
import '../services/firebase_service.dart';

// The details of the shop are saved in one document: settings/shop
class ShopRepository {
  final shop = FirebaseService.instance.db.collection('settings').doc('shop');

  Stream<ShopDetails> watchDetails() {
    return shop.snapshots().map((doc) {
      return doc.exists
          ? ShopDetails.fromMap(doc.data()!)
          : const ShopDetails();
    });
  }

  Future<void> save(ShopDetails details) => shop.set(details.toMap());
}
