import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/review.dart';
import '../services/firebase_service.dart';

class ReviewRepository {
  final reviews = FirebaseService.instance.db.collection('reviews');

  // Feedback for an order is saved under the order ID,
  // so every order has only one.
  Future<void> add(
    AppUser user,
    int rating,
    String comment, {
    String? orderCode,
  }) {
    return reviews.doc(orderCode).set({
      'userId': user.id,
      'customerName': user.name,
      'rating': rating,
      'comment': comment,
      'order': ?orderCode, // not saved for general feedback
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Gives null if the customer has not sent feedback for this order
  Stream<Review?> watchOrderReview(String orderCode) {
    return reviews.doc(orderCode).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : Review.fromMap(data);
    });
  }

  Stream<List<Review>> watchReviews() {
    return reviews.snapshots().map((result) {
      final list = [for (final doc in result.docs) Review.fromMap(doc.data())];
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }
}
