import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String customerName;
  final int rating; // 1 to 5 stars
  final String comment;
  final String order; // the order ID, or empty for general feedback
  final DateTime createdAt;

  Review({
    required this.customerName,
    required this.rating,
    required this.comment,
    this.order = '',
    required this.createdAt,
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    Timestamp? time = map['createdAt'];
    return Review(
      customerName: map['customerName'],
      rating: map['rating'],
      comment: map['comment'],
      order: map['order'] ?? '',
      createdAt: time?.toDate() ?? DateTime.now(),
    );
  }
}
