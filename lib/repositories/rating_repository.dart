import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/item_rating.dart';
import '../services/firebase_service.dart';

// Every customer has one document: ratings/(user id)
// It looks like this: {'Latte': 5, 'Mocha': 4}
class RatingRepository {
  final ratings = FirebaseService.instance.db.collection('ratings');

  // merge keeps the stars that the customer gave to the other items
  Future<void> rate(String userId, String itemName, int stars) {
    return ratings.doc(userId).set({itemName: stars}, SetOptions(merge: true));
  }

  Stream<List<ItemRating>> watchRatings() {
    return ratings.snapshots().map((result) {
      return [
        for (final doc in result.docs)
          for (final entry in doc.data().entries)
            if (entry.value is int && entry.value >= 1 && entry.value <= 5)
              ItemRating(doc.id, entry.key, entry.value),
      ];
    });
  }
}
